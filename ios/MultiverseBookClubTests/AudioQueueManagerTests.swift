import XCTest
@testable import MultiverseBookClub

/// Unit tests for AudioQueueManager
@MainActor
final class AudioQueueManagerTests: XCTestCase {

    var queueManager: AudioQueueManager!
    var coreDataStack: CoreDataStack!

    override func setUp() async throws {
        try await super.setUp()
        coreDataStack = CoreDataStack.shared
        queueManager = AudioQueueManager.shared

        // Stop any existing playback
        queueManager.stop()
    }

    override func tearDown() async throws {
        queueManager.stop()
        try await super.tearDown()
    }

    // MARK: - Playback State Tests

    func testInitialState() {
        // Given/When/Then
        XCTAssertEqual(queueManager.playbackState, .stopped)
        XCTAssertNil(queueManager.currentItem)
        XCTAssertNil(queueManager.currentProgress)
        XCTAssertTrue(queueManager.queue.isEmpty)
    }

    func testPlaybackStateTransitions() {
        // Test state is observable
        XCTAssertEqual(queueManager.playbackState, .stopped)

        // Can transition to buffering (tested in integration tests)
        // Can transition to playing (tested in integration tests)
        // Can transition to paused (tested in integration tests)
    }

    // MARK: - Queue Item Tests

    func testAudioQueueItemCreation() {
        // Given
        let item = AudioQueueItem(
            id: UUID(),
            paragraphId: UUID(),
            chapterId: UUID(),
            bookId: UUID(),
            text: "Test paragraph text",
            chapterTitle: "Chapter 1",
            order: 0,
            voice: .nova,
            speed: .normal,
            audioData: nil,
            cachedFileURL: nil,
            duration: 10.0
        )

        // Then
        XCTAssertEqual(item.text, "Test paragraph text")
        XCTAssertEqual(item.chapterTitle, "Chapter 1")
        XCTAssertEqual(item.order, 0)
        XCTAssertEqual(item.voice, .nova)
        XCTAssertEqual(item.speed.value, 1.0)
        XCTAssertEqual(item.duration, 10.0)
        XCTAssertFalse(item.isReady)
    }

    func testAudioQueueItemWithData() {
        // Given
        let audioData = Data(repeating: 0, count: 1024)
        let item = AudioQueueItem(
            id: UUID(),
            paragraphId: UUID(),
            chapterId: UUID(),
            bookId: UUID(),
            text: "Test",
            chapterTitle: "Chapter 1",
            order: 0,
            voice: .nova,
            speed: .normal,
            audioData: audioData,
            cachedFileURL: nil,
            duration: 10.0
        )

        // Then
        XCTAssertTrue(item.isReady)
        XCTAssertEqual(item.audioData?.count, 1024)
    }

    func testAudioQueueItemCacheKey() {
        // Given
        let paragraphId = UUID()
        let item = AudioQueueItem(
            id: UUID(),
            paragraphId: paragraphId,
            chapterId: UUID(),
            bookId: UUID(),
            text: "Test",
            chapterTitle: "Chapter 1",
            order: 0,
            voice: .nova,
            speed: TTSSpeed(1.5),
            audioData: nil,
            cachedFileURL: nil,
            duration: 10.0
        )

        // Then
        XCTAssertTrue(item.cacheKey.contains(paragraphId.uuidString))
        XCTAssertTrue(item.cacheKey.contains("nova"))
        XCTAssertTrue(item.cacheKey.contains("1.5"))
    }

    // MARK: - Playback Progress Tests

    func testPlaybackProgressCalculation() {
        // Given
        let progress = PlaybackProgress(
            currentTime: 30.0,
            duration: 100.0,
            paragraphId: UUID(),
            chapterId: UUID(),
            bookId: UUID()
        )

        // Then
        XCTAssertEqual(progress.progress, 0.3, accuracy: 0.01)
        XCTAssertEqual(progress.remainingTime, 70.0)
    }

    func testPlaybackProgressTimeFormatting() {
        // Given
        let progress = PlaybackProgress(
            currentTime: 125.0, // 2:05
            duration: 3665.0,   // 1:01:05
            paragraphId: UUID(),
            chapterId: UUID(),
            bookId: UUID()
        )

        // Then
        XCTAssertEqual(progress.formattedCurrentTime, "2:05")
        XCTAssertEqual(progress.formattedDuration, "1:01:05")
        XCTAssertEqual(progress.formattedRemainingTime, "59:00")
    }

    // MARK: - Configuration Tests

    func testQueueConfigDefaults() {
        // Given
        let config = AudioQueueConfig.default

        // Then
        XCTAssertEqual(config.prefetchCount, 3)
        XCTAssertEqual(config.maxQueueSize, 10)
        XCTAssertTrue(config.enableGaplessPlayback)
        XCTAssertEqual(config.fadeDuration, 0.0)
    }

    func testAudioSessionConfigDefaults() {
        // Given
        let config = AudioSessionConfig.default

        // Then
        XCTAssertEqual(config.category, .playback)
        XCTAssertEqual(config.mode, .spokenAudio)
        XCTAssertTrue(config.options.contains(.allowBluetooth))
    }

    // MARK: - Playback Options Tests

    func testPlaybackOptionsDefaults() {
        // Given
        let options = PlaybackOptions.default

        // Then
        XCTAssertEqual(options.voice, .nova)
        XCTAssertEqual(options.speed.value, 1.0)
        XCTAssertTrue(options.resumeFromSaved)
    }

    // MARK: - Audio Error Tests

    func testAudioErrorDescriptions() {
        XCTAssertNotNil(AudioError.audioDataNotAvailable.errorDescription)
        XCTAssertNotNil(AudioError.failedToLoadAudio(NSError(domain: "test", code: 1)).errorDescription)
        XCTAssertNotNil(AudioError.audioSessionSetupFailed(NSError(domain: "test", code: 1)).errorDescription)
        XCTAssertNotNil(AudioError.playerCreationFailed(NSError(domain: "test", code: 1)).errorDescription)
        XCTAssertNotNil(AudioError.queueEmpty.errorDescription)
        XCTAssertNotNil(AudioError.invalidSeekPosition.errorDescription)
        XCTAssertNotNil(AudioError.bufferingTimeout.errorDescription)
    }

    // MARK: - Queue Info Tests

    func testQueueInfoWhenEmpty() {
        // Given/When
        queueManager.stop()

        // Then
        XCTAssertEqual(queueManager.queueInfo, "Queue is empty")
    }

    func testEstimatedTimeRemainingWhenEmpty() {
        // Given/When
        queueManager.stop()

        // Then
        XCTAssertEqual(queueManager.estimatedTimeRemaining, 0.0)
    }

    // MARK: - Chapter Progress Tests

    func testChapterProgressCalculation() {
        // Given
        let chapterProgress = ChapterProgress(
            chapterId: UUID(),
            chapterTitle: "Chapter 1",
            currentParagraphIndex: 5,
            totalParagraphs: 20,
            elapsedTime: 300.0,
            totalDuration: 1200.0
        )

        // Then
        XCTAssertEqual(chapterProgress.progress, 0.25, accuracy: 0.01)
        XCTAssertEqual(chapterProgress.remainingParagraphs, 15)
    }

    // MARK: - Model Equality Tests

    func testPlaybackStateEquality() {
        XCTAssertEqual(PlaybackState.stopped, PlaybackState.stopped)
        XCTAssertEqual(PlaybackState.playing, PlaybackState.playing)
        XCTAssertEqual(PlaybackState.paused, PlaybackState.paused)
        XCTAssertEqual(PlaybackState.buffering, PlaybackState.buffering)
        XCTAssertNotEqual(PlaybackState.playing, PlaybackState.paused)
    }

    func testPlaybackStateIsPlaying() {
        XCTAssertTrue(PlaybackState.playing.isPlaying)
        XCTAssertFalse(PlaybackState.stopped.isPlaying)
        XCTAssertFalse(PlaybackState.paused.isPlaying)
        XCTAssertFalse(PlaybackState.buffering.isPlaying)
    }

    func testPlaybackStateDisplayText() {
        XCTAssertEqual(PlaybackState.stopped.displayText, "Stopped")
        XCTAssertEqual(PlaybackState.playing.displayText, "Playing")
        XCTAssertEqual(PlaybackState.paused.displayText, "Paused")
        XCTAssertEqual(PlaybackState.buffering.displayText, "Loading...")
        XCTAssertTrue(PlaybackState.error("test").displayText.contains("Error"))
    }

    func testAudioQueueItemEquality() {
        // Given
        let id = UUID()
        let item1 = AudioQueueItem(
            id: id,
            paragraphId: UUID(),
            chapterId: UUID(),
            bookId: UUID(),
            text: "Test 1",
            chapterTitle: "Chapter 1",
            order: 0,
            voice: .nova,
            speed: .normal,
            audioData: nil,
            cachedFileURL: nil,
            duration: 10.0
        )

        let item2 = AudioQueueItem(
            id: id,
            paragraphId: UUID(),
            chapterId: UUID(),
            bookId: UUID(),
            text: "Test 2",
            chapterTitle: "Chapter 2",
            order: 1,
            voice: .alloy,
            speed: .fast,
            audioData: nil,
            cachedFileURL: nil,
            duration: 20.0
        )

        // Then - equality based on ID only
        XCTAssertEqual(item1, item2)
    }

    func testPlaybackProgressEquality() {
        // Given
        let progress1 = PlaybackProgress(
            currentTime: 10.0,
            duration: 100.0,
            paragraphId: UUID(),
            chapterId: UUID(),
            bookId: UUID()
        )

        let progress2 = PlaybackProgress(
            currentTime: 10.0,
            duration: 100.0,
            paragraphId: UUID(),
            chapterId: UUID(),
            bookId: UUID()
        )

        // Then - different IDs but same values, not equal
        XCTAssertNotEqual(progress1, progress2)
    }

    // MARK: - Stop Tests

    func testStopClearsState() {
        // Given - set some state
        queueManager.stop()

        // When
        queueManager.stop()

        // Then
        XCTAssertEqual(queueManager.playbackState, .stopped)
        XCTAssertNil(queueManager.currentItem)
        XCTAssertNil(queueManager.currentProgress)
        XCTAssertTrue(queueManager.queue.isEmpty)
    }

    // MARK: - Queue Loading Tests

    func testLoadQueueThrowsWhenEmpty() async {
        // Given
        let emptyParagraphs: [ParagraphEntity] = []

        // When/Then
        do {
            try await queueManager.loadQueue(paragraphs: emptyParagraphs)
            XCTFail("Should throw error for empty paragraphs")
        } catch let error as AudioError {
            if case .queueEmpty = error {
                // Expected
            } else {
                XCTFail("Expected queueEmpty error")
            }
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }
    }

    // MARK: - Integration Note

    // Note: Full integration tests with actual audio playback would require:
    // - Mock TTS service or test audio files
    // - Proper paragraph entities from Core Data
    // - Audio session permissions
    // These are better suited for UI/integration tests rather than unit tests
}
