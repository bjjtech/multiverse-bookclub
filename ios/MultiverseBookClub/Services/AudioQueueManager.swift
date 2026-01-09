import Foundation
import AVFoundation
import Combine

/// Manages audio playback queue with pre-fetching and gapless playback
@MainActor
class AudioQueueManager: NSObject, ObservableObject {

    // MARK: - Published Properties

    @Published var playbackState: PlaybackState = .stopped
    @Published var currentItem: AudioQueueItem?
    @Published var currentProgress: PlaybackProgress?
    @Published var queue: [AudioQueueItem] = []
    @Published var isBuffering: Bool = false

    // MARK: - Dependencies

    private let ttsService: TTSService
    private let cacheManager: AudioCacheManager
    private let coreDataStack: CoreDataStack
    private let config: AudioQueueConfig

    // MARK: - Audio Player

    private var audioPlayer: AVAudioPlayer?
    private var progressTimer: Timer?

    // MARK: - Queue Management

    private var prefetchTasks: [UUID: Task<Void, Never>] = [:]
    private var currentItemIndex: Int = 0

    // MARK: - Initialization

    static let shared = AudioQueueManager(
        ttsService: .shared,
        cacheManager: .shared,
        coreDataStack: .shared
    )

    init(
        ttsService: TTSService = .shared,
        cacheManager: AudioCacheManager = .shared,
        coreDataStack: CoreDataStack = .shared,
        config: AudioQueueConfig = .default
    ) {
        self.ttsService = ttsService
        self.cacheManager = cacheManager
        self.coreDataStack = coreDataStack
        self.config = config
        super.init()

        setupAudioSession()
        setupNotifications()
    }

    // MARK: - Audio Session Setup

    private func setupAudioSession() {
        let sessionConfig = AudioSessionConfig.default
        let session = AVAudioSession.sharedInstance()

        do {
            try session.setCategory(
                sessionConfig.category,
                mode: sessionConfig.mode,
                options: sessionConfig.options
            )
            try session.setActive(true)
        } catch {
            print("❌ Failed to setup audio session: \(error)")
            playbackState = .error("Failed to setup audio session")
        }
    }

    private func setupNotifications() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleInterruption),
            name: AVAudioSession.interruptionNotification,
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleRouteChange),
            name: AVAudioSession.routeChangeNotification,
            object: nil
        )
    }

    // MARK: - Queue Loading

    /// Load paragraphs into the queue for playback
    func loadQueue(
        paragraphs: [ParagraphEntity],
        startIndex: Int = 0,
        options: PlaybackOptions = .default
    ) async throws {
        guard !paragraphs.isEmpty else {
            throw AudioError.queueEmpty
        }

        // Clear existing queue
        queue.removeAll()
        currentItemIndex = startIndex

        // Create queue items
        let queueItems = paragraphs.enumerated().map { index, paragraph in
            AudioQueueItem(
                id: UUID(),
                paragraphId: paragraph.id,
                chapterId: paragraph.chapter?.id ?? UUID(),
                bookId: paragraph.chapter?.book?.id ?? UUID(),
                text: paragraph.text,
                chapterTitle: paragraph.chapter?.title ?? "Unknown Chapter",
                order: index,
                voice: options.voice,
                speed: options.speed,
                audioData: nil,
                cachedFileURL: nil,
                duration: ttsService.estimateDuration(text: paragraph.text, speed: options.speed)
            )
        }

        queue = queueItems

        // Pre-fetch initial items
        await prefetchUpcoming()
    }

    // MARK: - Playback Control

    /// Start or resume playback
    func play() async throws {
        guard let item = getCurrentItem() else {
            throw AudioError.queueEmpty
        }

        // If already playing, do nothing
        if case .playing = playbackState {
            return
        }

        // If paused, resume
        if case .paused = playbackState, let player = audioPlayer {
            player.play()
            playbackState = .playing
            startProgressTimer()
            return
        }

        // Start new playback
        try await playItem(item)
    }

    /// Pause playback
    func pause() {
        audioPlayer?.pause()
        playbackState = .paused
        stopProgressTimer()
        saveProgress()
    }

    /// Stop playback and clear queue
    func stop() {
        audioPlayer?.stop()
        audioPlayer = nil
        playbackState = .stopped
        stopProgressTimer()
        currentItem = nil
        currentProgress = nil
        queue.removeAll()
        cancelAllPrefetchTasks()
    }

    /// Skip to next paragraph
    func skipToNext() async throws {
        guard currentItemIndex < queue.count - 1 else {
            // Reached end of queue
            stop()
            return
        }

        currentItemIndex += 1
        try await playCurrentIndex()
    }

    /// Skip to previous paragraph
    func skipToPrevious() async throws {
        guard currentItemIndex > 0 else {
            // At beginning, restart current
            try await playCurrentIndex()
            return
        }

        currentItemIndex -= 1
        try await playCurrentIndex()
    }

    /// Skip forward by specified seconds
    func skipForward(seconds: TimeInterval = 30) {
        guard let player = audioPlayer else { return }

        let newTime = min(player.currentTime + seconds, player.duration)
        player.currentTime = newTime
        updateProgress()
    }

    /// Skip backward by specified seconds
    func skipBackward(seconds: TimeInterval = 15) {
        guard let player = audioPlayer else { return }

        let newTime = max(player.currentTime - seconds, 0)
        player.currentTime = newTime
        updateProgress()
    }

    /// Seek to specific time in current item
    func seek(to time: TimeInterval) throws {
        guard let player = audioPlayer else {
            throw AudioError.queueEmpty
        }

        guard time >= 0 && time <= player.duration else {
            throw AudioError.invalidSeekPosition
        }

        player.currentTime = time
        updateProgress()
    }

    /// Change playback speed
    func setSpeed(_ speed: TTSSpeed) async throws {
        // Note: AVAudioPlayer doesn't support rate changes for pre-recorded audio
        // We need to regenerate with new speed
        let currentTime = audioPlayer?.currentTime ?? 0
        let wasPlaying = playbackState.isPlaying

        // Update queue items with new speed
        queue = queue.map { item in
            var updated = item
            updated.audioData = nil
            updated.cachedFileURL = nil
            return updated
        }

        // Reload current item
        try await playCurrentIndex()

        // Restore position
        if let player = audioPlayer {
            player.currentTime = min(currentTime, player.duration)
        }

        if !wasPlaying {
            pause()
        }
    }

    // MARK: - Private Playback Methods

    private func playCurrentIndex() async throws {
        guard let item = getCurrentItem() else {
            throw AudioError.queueEmpty
        }

        try await playItem(item)
    }

    private func playItem(_ item: AudioQueueItem) async throws {
        playbackState = .buffering
        isBuffering = true

        do {
            // Get audio data (from cache or generate)
            let audioData = try await getAudioData(for: item)

            // Create and configure player
            let player = try AVAudioPlayer(data: audioData)
            player.delegate = self
            player.prepareToPlay()

            // Update state
            audioPlayer = player
            currentItem = item
            playbackState = .playing
            isBuffering = false

            // Start playback
            player.play()
            startProgressTimer()

            // Pre-fetch upcoming items
            await prefetchUpcoming()

        } catch {
            playbackState = .error(error.localizedDescription)
            isBuffering = false
            throw AudioError.failedToLoadAudio(error)
        }
    }

    private func getCurrentItem() -> AudioQueueItem? {
        guard currentItemIndex < queue.count else { return nil }
        return queue[currentItemIndex]
    }

    // MARK: - Audio Data Management

    private func getAudioData(for item: AudioQueueItem) async throws -> Data {
        // Check if item already has audio data
        if let audioData = item.audioData {
            return audioData
        }

        // Check cache
        if let cachedData = cacheManager.retrieve(
            paragraphId: item.paragraphId,
            voiceId: item.voice.rawValue,
            speed: Float(item.speed.value)
        ) {
            updateQueueItem(item.id, audioData: cachedData)
            return cachedData
        }

        // Generate new audio
        let response = try await ttsService.generateSpeech(
            text: item.text,
            voice: item.voice,
            speed: item.speed
        )

        // Cache the audio
        try? cacheManager.store(
            audioData: response.audioData,
            paragraphId: item.paragraphId,
            voiceId: item.voice.rawValue,
            speed: Float(item.speed.value),
            duration: response.estimatedDurationSeconds
        )

        // Update queue item
        updateQueueItem(item.id, audioData: response.audioData)

        return response.audioData
    }

    private func updateQueueItem(_ id: UUID, audioData: Data) {
        if let index = queue.firstIndex(where: { $0.id == id }) {
            queue[index].audioData = audioData
        }
    }

    // MARK: - Pre-fetching

    private func prefetchUpcoming() async {
        let startIndex = currentItemIndex + 1
        let endIndex = min(startIndex + config.prefetchCount, queue.count)

        for index in startIndex..<endIndex {
            let item = queue[index]

            // Skip if already fetching or has data
            if prefetchTasks[item.id] != nil || item.isReady {
                continue
            }

            // Create prefetch task
            let task = Task {
                do {
                    _ = try await getAudioData(for: item)
                    print("✅ Pre-fetched: \(item.chapterTitle) (paragraph \(item.order))")
                } catch {
                    print("⚠️ Pre-fetch failed: \(error)")
                }
                prefetchTasks.removeValue(forKey: item.id)
            }

            prefetchTasks[item.id] = task
        }
    }

    private func cancelAllPrefetchTasks() {
        prefetchTasks.values.forEach { $0.cancel() }
        prefetchTasks.removeAll()
    }

    // MARK: - Progress Tracking

    private func startProgressTimer() {
        stopProgressTimer()

        progressTimer = Timer.scheduledTimer(
            withTimeInterval: 0.1,
            repeats: true
        ) { [weak self] _ in
            self?.updateProgress()
        }
    }

    private func stopProgressTimer() {
        progressTimer?.invalidate()
        progressTimer = nil
    }

    private func updateProgress() {
        guard let player = audioPlayer,
              let item = currentItem else {
            return
        }

        currentProgress = PlaybackProgress(
            currentTime: player.currentTime,
            duration: player.duration,
            paragraphId: item.paragraphId,
            chapterId: item.chapterId,
            bookId: item.bookId
        )
    }

    private func saveProgress() {
        guard let progress = currentProgress else { return }

        // TODO: Save to Core Data PlaybackState entity
        // This will be implemented when we integrate with persistence layer
        print("💾 Saving progress: \(progress.formattedCurrentTime) / \(progress.formattedDuration)")
    }

    // MARK: - Interruption Handling

    @objc private func handleInterruption(notification: Notification) {
        guard let userInfo = notification.userInfo,
              let typeValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: typeValue) else {
            return
        }

        switch type {
        case .began:
            // Interruption began (e.g., phone call)
            pause()
        case .ended:
            // Interruption ended
            if let optionsValue = userInfo[AVAudioSessionInterruptionOptionKey] as? UInt {
                let options = AVAudioSession.InterruptionOptions(rawValue: optionsValue)
                if options.contains(.shouldResume) {
                    Task {
                        try? await play()
                    }
                }
            }
        @unknown default:
            break
        }
    }

    @objc private func handleRouteChange(notification: Notification) {
        guard let userInfo = notification.userInfo,
              let reasonValue = userInfo[AVAudioSessionRouteChangeReasonKey] as? UInt,
              let reason = AVAudioSession.RouteChangeReason(rawValue: reasonValue) else {
            return
        }

        switch reason {
        case .oldDeviceUnavailable:
            // Headphones unplugged, pause playback
            pause()
        default:
            break
        }
    }

    // MARK: - Cleanup

    nonisolated deinit {
        NotificationCenter.default.removeObserver(self)
        // Note: Can't call @MainActor methods from deinit
        // Timer and tasks will be cleaned up automatically
    }
}

// MARK: - AVAudioPlayerDelegate

extension AudioQueueManager: AVAudioPlayerDelegate {

    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor in
            guard flag else {
                playbackState = .error("Playback failed")
                return
            }

            // Move to next item
            do {
                try await skipToNext()
            } catch {
                print("❌ Failed to skip to next: \(error)")
                stop()
            }
        }
    }

    nonisolated func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        Task { @MainActor in
            let errorMessage = error?.localizedDescription ?? "Unknown decode error"
            playbackState = .error(errorMessage)
            print("❌ Audio decode error: \(errorMessage)")
        }
    }
}

// MARK: - Queue Info

extension AudioQueueManager {

    /// Get information about the current queue
    var queueInfo: String {
        guard !queue.isEmpty else {
            return "Queue is empty"
        }

        let current = currentItemIndex + 1
        let total = queue.count
        let remaining = total - current

        return "Paragraph \(current) of \(total) (\(remaining) remaining)"
    }

    /// Get estimated time remaining in queue
    var estimatedTimeRemaining: TimeInterval {
        guard currentItemIndex < queue.count else { return 0 }

        let remainingItems = queue[currentItemIndex..<queue.count]
        let totalDuration = remainingItems.reduce(0.0) { $0 + $1.duration }

        // Subtract elapsed time from current item
        if let progress = currentProgress {
            return totalDuration - progress.currentTime
        }

        return totalDuration
    }
}
