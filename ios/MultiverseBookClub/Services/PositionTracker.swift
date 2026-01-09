import Foundation
import CoreData
import Combine
import UIKit

/// Manages playback position tracking with automatic persistence
/// Core principle: Never lose your place. 100% persistence, zero data loss.
class PositionTracker: ObservableObject {

    // MARK: - Singleton

    static let shared = PositionTracker()

    // MARK: - Published Properties

    /// Current playback position (for UI observation)
    @Published private(set) var currentPosition: PlaybackPosition?

    /// Whether position is being actively tracked
    @Published private(set) var isTracking: Bool = false

    // MARK: - Private Properties

    private let coreDataStack = CoreDataStack.shared
    private var autosaveTimer: Timer?
    private var backgroundTask: UIBackgroundTaskIdentifier = .invalid
    private var cancellables = Set<AnyCancellable>()

    /// Auto-save interval (10 seconds during playback)
    private let autosaveInterval: TimeInterval = 10.0

    /// Last save timestamp (to avoid excessive saves)
    private var lastSaveTime: Date?

    /// Minimum time between saves (0.5 seconds)
    private let minimumSaveInterval: TimeInterval = 0.5

    // MARK: - Initialization

    private init() {
        setupAppLifecycleObservers()
    }

    // MARK: - Setup

    private func setupAppLifecycleObservers() {
        // Save position when app enters background
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appDidEnterBackground),
            name: UIApplication.didEnterBackgroundNotification,
            object: nil
        )

        // Save position when app will terminate
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appWillTerminate),
            name: UIApplication.willTerminateNotification,
            object: nil
        )

        // Save position when app becomes inactive (e.g., control center, phone call)
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appWillResignActive),
            name: UIApplication.willResignActiveNotification,
            object: nil
        )
    }

    // MARK: - Position Tracking

    /// Start tracking position for a book
    func startTracking(book: BookEntity) {
        isTracking = true

        // Load or create playback state
        let state = getOrCreatePlaybackState(for: book)

        // Set current position
        currentPosition = PlaybackPosition(from: state, book: book)

        // Start auto-save timer
        startAutosaveTimer()
    }

    /// Stop tracking position
    func stopTracking(saveFirst: Bool = true) {
        if saveFirst {
            saveCurrentPosition()
        }

        isTracking = false
        stopAutosaveTimer()
        currentPosition = nil
    }

    /// Update current position (called frequently during playback)
    func updatePosition(
        book: BookEntity,
        chapterIndex: Int32,
        paragraphIndex: Int32,
        wordIndex: Int32 = 0,
        audioOffset: Double
    ) {
        guard isTracking else { return }

        // Update in-memory position
        currentPosition = PlaybackPosition(
            bookId: book.id!,
            chapterIndex: chapterIndex,
            paragraphIndex: paragraphIndex,
            wordIndex: wordIndex,
            audioOffset: audioOffset,
            updatedAt: Date()
        )

        // Debounced save (don't save every single update)
        if shouldSaveNow() {
            saveCurrentPosition()
        }
    }

    /// Update audio offset only (for fine-grained tracking during playback)
    func updateAudioOffset(_ offset: Double) {
        guard isTracking, var position = currentPosition else { return }

        position.audioOffset = offset
        position.updatedAt = Date()
        currentPosition = position

        // Don't save on every offset update (too frequent)
        // Auto-save timer will handle periodic saves
    }

    /// Update playback speed
    func updatePlaybackSpeed(_ speed: Float, for book: BookEntity) {
        guard let state = book.playbackState else { return }

        state.updatePlaybackSpeed(speed)
        coreDataStack.saveContext()
    }

    /// Update voice
    func updateVoice(_ voiceId: String, for book: BookEntity) {
        guard let state = book.playbackState else { return }

        state.updateVoice(voiceId)
        coreDataStack.saveContext()
    }

    // MARK: - Position Persistence

    /// Save current position to Core Data (with debouncing)
    @discardableResult
    func saveCurrentPosition() -> Bool {
        guard let position = currentPosition else {
            return false
        }

        // Get the book
        let context = coreDataStack.viewContext
        let fetchRequest: NSFetchRequest<BookEntity> = BookEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id == %@", position.bookId as CVarArg)

        guard let book = try? context.fetch(fetchRequest).first else {
            print("⚠️ PositionTracker: Could not find book for position save")
            return false
        }

        // Get or create playback state
        let state = getOrCreatePlaybackState(for: book)

        // Update the state
        state.updatePosition(
            chapterIndex: position.chapterIndex,
            paragraphIndex: position.paragraphIndex,
            wordIndex: position.wordIndex,
            audioOffset: position.audioOffset
        )

        // Save to Core Data
        coreDataStack.saveContext()

        lastSaveTime = Date()

        print("💾 Position saved: Ch\(position.chapterIndex) Para\(position.paragraphIndex) Word\(position.wordIndex) @\(String(format: "%.1f", position.audioOffset))s")

        return true
    }

    /// Force save position immediately (for critical events like pause, seek)
    func forceSavePosition() {
        lastSaveTime = nil  // Reset debounce
        saveCurrentPosition()
    }

    /// Get or create playback state for a book
    private func getOrCreatePlaybackState(for book: BookEntity) -> PlaybackStateEntity {
        if let existingState = book.playbackState {
            return existingState
        }

        // Create new state
        let context = coreDataStack.viewContext
        let newState = PlaybackStateEntity(
            context: context,
            book: book
        )

        book.playbackState = newState
        coreDataStack.saveContext()

        return newState
    }

    // MARK: - Position Retrieval & Resume

    /// Get saved position for a book
    func getSavedPosition(for book: BookEntity) -> PlaybackPosition? {
        guard let state = book.playbackState else {
            return nil
        }

        return PlaybackPosition(from: state, book: book)
    }

    /// Check if a book has a saved position
    func hasSavedPosition(for book: BookEntity) -> Bool {
        return book.playbackState != nil
    }

    /// Resume playback at saved position
    func resumePlayback(for book: BookEntity) -> PlaybackPosition? {
        guard let position = getSavedPosition(for: book) else {
            return nil
        }

        // Start tracking
        startTracking(book: book)

        return position
    }

    /// Reset position to beginning
    func resetPosition(for book: BookEntity) {
        guard let state = book.playbackState else { return }

        state.reset()
        coreDataStack.saveContext()

        // Update current position if tracking this book
        if let current = currentPosition, current.bookId == book.id {
            currentPosition = PlaybackPosition(from: state, book: book)
        }
    }

    // MARK: - Event Handlers (Pause, Seek, Skip)

    /// Called when user pauses playback
    func onPause() {
        forceSavePosition()
    }

    /// Called when user seeks to a new position
    func onSeek(to position: PlaybackPosition) {
        currentPosition = position
        forceSavePosition()
    }

    /// Called when user skips forward/backward
    func onSkip(seconds: Double) {
        guard var position = currentPosition else { return }

        position.audioOffset += seconds
        position.updatedAt = Date()
        currentPosition = position

        forceSavePosition()
    }

    /// Called when user changes chapter
    func onChapterChange(to chapterIndex: Int32) {
        guard var position = currentPosition else { return }

        position.chapterIndex = chapterIndex
        position.paragraphIndex = 0
        position.wordIndex = 0
        position.audioOffset = 0
        position.updatedAt = Date()
        currentPosition = position

        forceSavePosition()
    }

    // MARK: - App Lifecycle Handlers

    @objc private func appDidEnterBackground() {
        print("📱 App entering background - saving position")

        // Begin background task to ensure save completes
        beginBackgroundTask()

        // Save position
        forceSavePosition()

        // Stop auto-save timer (not needed in background)
        stopAutosaveTimer()

        // End background task
        endBackgroundTask()
    }

    @objc private func appWillTerminate() {
        print("📱 App will terminate - saving position")
        forceSavePosition()
    }

    @objc private func appWillResignActive() {
        print("📱 App will resign active - saving position")
        forceSavePosition()
    }

    // MARK: - Auto-save Timer

    private func startAutosaveTimer() {
        stopAutosaveTimer()  // Clear any existing timer

        autosaveTimer = Timer.scheduledTimer(
            withTimeInterval: autosaveInterval,
            repeats: true
        ) { [weak self] _ in
            self?.saveCurrentPosition()
        }
    }

    private func stopAutosaveTimer() {
        autosaveTimer?.invalidate()
        autosaveTimer = nil
    }

    // MARK: - Debouncing Logic

    private func shouldSaveNow() -> Bool {
        guard let lastSave = lastSaveTime else {
            return true  // Never saved, so save now
        }

        let timeSinceLastSave = Date().timeIntervalSince(lastSave)
        return timeSinceLastSave >= minimumSaveInterval
    }

    // MARK: - Background Task Management

    private func beginBackgroundTask() {
        backgroundTask = UIApplication.shared.beginBackgroundTask { [weak self] in
            self?.endBackgroundTask()
        }
    }

    private func endBackgroundTask() {
        if backgroundTask != .invalid {
            UIApplication.shared.endBackgroundTask(backgroundTask)
            backgroundTask = .invalid
        }
    }

    // MARK: - Statistics & Debug

    /// Get position statistics for a book
    func getPositionStats(for book: BookEntity) -> PositionStatistics? {
        guard let state = book.playbackState else {
            return nil
        }

        let totalWords = book.totalWordCount
        let currentWord = state.currentWordIndex
        let progressPercentage = totalWords > 0 ? Double(currentWord) / Double(totalWords) * 100 : 0

        return PositionStatistics(
            totalWords: totalWords,
            currentWord: currentWord,
            progressPercentage: progressPercentage,
            chapterIndex: state.chapterIndex,
            paragraphIndex: state.paragraphIndex,
            lastUpdated: state.updatedAt
        )
    }

    // MARK: - Cleanup

    deinit {
        NotificationCenter.default.removeObserver(self)
        stopAutosaveTimer()
    }
}

// MARK: - PlaybackPosition Model

/// Represents a specific position in a book
struct PlaybackPosition: Equatable {
    var bookId: UUID
    var chapterIndex: Int32
    var paragraphIndex: Int32
    var wordIndex: Int32
    var audioOffset: Double  // Seconds into current audio segment
    var updatedAt: Date

    init(
        bookId: UUID,
        chapterIndex: Int32,
        paragraphIndex: Int32,
        wordIndex: Int32,
        audioOffset: Double,
        updatedAt: Date = Date()
    ) {
        self.bookId = bookId
        self.chapterIndex = chapterIndex
        self.paragraphIndex = paragraphIndex
        self.wordIndex = wordIndex
        self.audioOffset = audioOffset
        self.updatedAt = updatedAt
    }

    init(from state: PlaybackStateEntity, book: BookEntity) {
        self.bookId = book.id!
        self.chapterIndex = state.chapterIndex
        self.paragraphIndex = state.paragraphIndex
        self.wordIndex = state.wordIndex
        self.audioOffset = state.audioOffset
        self.updatedAt = state.updatedAt
    }
}

// MARK: - Position Statistics

struct PositionStatistics {
    let totalWords: Int64
    let currentWord: Int64
    let progressPercentage: Double
    let chapterIndex: Int32
    let paragraphIndex: Int32
    let lastUpdated: Date

    var progressString: String {
        return String(format: "%.1f%%", progressPercentage)
    }
}
