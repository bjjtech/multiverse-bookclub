import XCTest
import CoreData
@testable import MultiverseBookClub

final class PositionTrackerTests: XCTestCase {

    var positionTracker: PositionTracker!
    var coreDataStack: CoreDataStack!
    var testBook: BookEntity!
    var testChapter: ChapterEntity!

    override func setUpWithError() throws {
        try super.setUpWithError()

        positionTracker = PositionTracker.shared
        coreDataStack = CoreDataStack.shared

        // Create test book
        let context = coreDataStack.viewContext
        testBook = BookEntity(
            context: context,
            title: "Test Book",
            author: "Test Author",
            totalWordCount: 10000
        )

        // Create test chapter
        testChapter = ChapterEntity(
            context: context,
            index: 0,
            title: "Chapter 1",
            wordCount: 1000,
            startWord: 0,
            book: testBook
        )

        coreDataStack.saveContext()

        // Stop any ongoing tracking
        positionTracker.stopTracking(saveFirst: false)
    }

    override func tearDownWithError() throws {
        // Stop tracking
        positionTracker.stopTracking(saveFirst: false)

        // Clean up test data
        if let state = testBook.playbackState {
            coreDataStack.viewContext.delete(state)
        }
        coreDataStack.viewContext.delete(testChapter)
        coreDataStack.viewContext.delete(testBook)
        coreDataStack.saveContext()

        positionTracker = nil
        coreDataStack = nil
        testBook = nil
        testChapter = nil

        try super.tearDownWithError()
    }

    // MARK: - Tracking Tests

    func testStartTracking() {
        positionTracker.startTracking(book: testBook)

        XCTAssertTrue(positionTracker.isTracking)
        XCTAssertNotNil(positionTracker.currentPosition)
        XCTAssertEqual(positionTracker.currentPosition?.bookId, testBook.id)
    }

    func testStopTracking() {
        positionTracker.startTracking(book: testBook)
        XCTAssertTrue(positionTracker.isTracking)

        positionTracker.stopTracking()

        XCTAssertFalse(positionTracker.isTracking)
        XCTAssertNil(positionTracker.currentPosition)
    }

    func testStopTrackingWithSave() {
        positionTracker.startTracking(book: testBook)
        positionTracker.updatePosition(
            book: testBook,
            chapterIndex: 1,
            paragraphIndex: 5,
            wordIndex: 10,
            audioOffset: 15.5
        )

        positionTracker.stopTracking(saveFirst: true)

        // Verify position was saved
        let savedPosition = positionTracker.getSavedPosition(for: testBook)
        XCTAssertNotNil(savedPosition)
        XCTAssertEqual(savedPosition?.chapterIndex, 1)
        XCTAssertEqual(savedPosition?.paragraphIndex, 5)
    }

    // MARK: - Position Update Tests

    func testUpdatePosition() {
        positionTracker.startTracking(book: testBook)

        positionTracker.updatePosition(
            book: testBook,
            chapterIndex: 2,
            paragraphIndex: 10,
            wordIndex: 50,
            audioOffset: 25.3
        )

        let position = positionTracker.currentPosition
        XCTAssertNotNil(position)
        XCTAssertEqual(position?.chapterIndex, 2)
        XCTAssertEqual(position?.paragraphIndex, 10)
        XCTAssertEqual(position?.wordIndex, 50)
        XCTAssertEqual(position?.audioOffset, 25.3, accuracy: 0.01)
    }

    func testUpdateAudioOffset() {
        positionTracker.startTracking(book: testBook)

        positionTracker.updateAudioOffset(12.5)

        XCTAssertEqual(positionTracker.currentPosition?.audioOffset, 12.5, accuracy: 0.01)
    }

    func testUpdatePlaybackSpeed() {
        positionTracker.startTracking(book: testBook)

        positionTracker.updatePlaybackSpeed(1.5, for: testBook)

        let state = testBook.playbackState
        XCTAssertNotNil(state)
        XCTAssertEqual(state?.playbackSpeed, 1.5, accuracy: 0.01)
    }

    func testUpdateVoice() {
        positionTracker.startTracking(book: testBook)

        positionTracker.updateVoice("alloy", for: testBook)

        let state = testBook.playbackState
        XCTAssertNotNil(state)
        XCTAssertEqual(state?.voiceId, "alloy")
    }

    // MARK: - Persistence Tests

    func testSaveCurrentPosition() {
        positionTracker.startTracking(book: testBook)
        positionTracker.updatePosition(
            book: testBook,
            chapterIndex: 3,
            paragraphIndex: 15,
            wordIndex: 100,
            audioOffset: 42.7
        )

        let success = positionTracker.saveCurrentPosition()

        XCTAssertTrue(success)

        // Verify saved to Core Data
        let state = testBook.playbackState
        XCTAssertNotNil(state)
        XCTAssertEqual(state?.chapterIndex, 3)
        XCTAssertEqual(state?.paragraphIndex, 15)
        XCTAssertEqual(state?.wordIndex, 100)
        XCTAssertEqual(state?.audioOffset, 42.7, accuracy: 0.01)
    }

    func testForceSavePosition() {
        positionTracker.startTracking(book: testBook)
        positionTracker.updatePosition(
            book: testBook,
            chapterIndex: 1,
            paragraphIndex: 2,
            wordIndex: 3,
            audioOffset: 4.5
        )

        positionTracker.forceSavePosition()

        // Verify saved
        let state = testBook.playbackState
        XCTAssertNotNil(state)
        XCTAssertEqual(state?.chapterIndex, 1)
    }

    func testSaveWithoutTracking() {
        // Should not crash, should return false
        let success = positionTracker.saveCurrentPosition()
        XCTAssertFalse(success)
    }

    // MARK: - Position Retrieval Tests

    func testGetSavedPosition() {
        positionTracker.startTracking(book: testBook)
        positionTracker.updatePosition(
            book: testBook,
            chapterIndex: 5,
            paragraphIndex: 20,
            wordIndex: 150,
            audioOffset: 33.3
        )
        positionTracker.forceSavePosition()

        positionTracker.stopTracking(saveFirst: false)

        // Retrieve saved position
        let savedPosition = positionTracker.getSavedPosition(for: testBook)

        XCTAssertNotNil(savedPosition)
        XCTAssertEqual(savedPosition?.chapterIndex, 5)
        XCTAssertEqual(savedPosition?.paragraphIndex, 20)
        XCTAssertEqual(savedPosition?.wordIndex, 150)
        XCTAssertEqual(savedPosition?.audioOffset, 33.3, accuracy: 0.01)
    }

    func testHasSavedPosition() {
        // Initially no saved position
        XCTAssertFalse(positionTracker.hasSavedPosition(for: testBook))

        // Save a position
        positionTracker.startTracking(book: testBook)
        positionTracker.forceSavePosition()

        // Now should have saved position
        XCTAssertTrue(positionTracker.hasSavedPosition(for: testBook))
    }

    func testResumePlayback() {
        // Save a position
        positionTracker.startTracking(book: testBook)
        positionTracker.updatePosition(
            book: testBook,
            chapterIndex: 4,
            paragraphIndex: 12,
            wordIndex: 80,
            audioOffset: 19.5
        )
        positionTracker.forceSavePosition()
        positionTracker.stopTracking(saveFirst: false)

        // Resume playback
        let resumedPosition = positionTracker.resumePlayback(for: testBook)

        XCTAssertNotNil(resumedPosition)
        XCTAssertEqual(resumedPosition?.chapterIndex, 4)
        XCTAssertEqual(resumedPosition?.paragraphIndex, 12)
        XCTAssertTrue(positionTracker.isTracking)
    }

    func testResumePlaybackWithoutSavedPosition() {
        // Try to resume without saved position
        let resumedPosition = positionTracker.resumePlayback(for: testBook)

        XCTAssertNil(resumedPosition)
    }

    func testResetPosition() {
        positionTracker.startTracking(book: testBook)
        positionTracker.updatePosition(
            book: testBook,
            chapterIndex: 10,
            paragraphIndex: 50,
            wordIndex: 500,
            audioOffset: 100.0
        )
        positionTracker.forceSavePosition()

        positionTracker.resetPosition(for: testBook)

        let position = positionTracker.getSavedPosition(for: testBook)
        XCTAssertEqual(position?.chapterIndex, 0)
        XCTAssertEqual(position?.paragraphIndex, 0)
        XCTAssertEqual(position?.wordIndex, 0)
        XCTAssertEqual(position?.audioOffset, 0, accuracy: 0.01)
    }

    // MARK: - Event Handler Tests

    func testOnPause() {
        positionTracker.startTracking(book: testBook)
        positionTracker.updatePosition(
            book: testBook,
            chapterIndex: 1,
            paragraphIndex: 5,
            wordIndex: 10,
            audioOffset: 5.5
        )

        positionTracker.onPause()

        // Verify position was saved
        let state = testBook.playbackState
        XCTAssertEqual(state?.chapterIndex, 1)
        XCTAssertEqual(state?.paragraphIndex, 5)
    }

    func testOnSeek() {
        positionTracker.startTracking(book: testBook)

        let newPosition = PlaybackPosition(
            bookId: testBook.id!,
            chapterIndex: 7,
            paragraphIndex: 25,
            wordIndex: 200,
            audioOffset: 55.5
        )

        positionTracker.onSeek(to: newPosition)

        // Verify position updated and saved
        let currentPosition = positionTracker.currentPosition
        XCTAssertEqual(currentPosition?.chapterIndex, 7)
        XCTAssertEqual(currentPosition?.paragraphIndex, 25)

        let state = testBook.playbackState
        XCTAssertEqual(state?.chapterIndex, 7)
    }

    func testOnSkip() {
        positionTracker.startTracking(book: testBook)
        positionTracker.updatePosition(
            book: testBook,
            chapterIndex: 1,
            paragraphIndex: 5,
            wordIndex: 10,
            audioOffset: 10.0
        )

        positionTracker.onSkip(seconds: 15.0)

        let position = positionTracker.currentPosition
        XCTAssertEqual(position?.audioOffset, 25.0, accuracy: 0.01)
    }

    func testOnSkipBackward() {
        positionTracker.startTracking(book: testBook)
        positionTracker.updatePosition(
            book: testBook,
            chapterIndex: 1,
            paragraphIndex: 5,
            wordIndex: 10,
            audioOffset: 30.0
        )

        positionTracker.onSkip(seconds: -15.0)

        let position = positionTracker.currentPosition
        XCTAssertEqual(position?.audioOffset, 15.0, accuracy: 0.01)
    }

    func testOnChapterChange() {
        positionTracker.startTracking(book: testBook)
        positionTracker.updatePosition(
            book: testBook,
            chapterIndex: 1,
            paragraphIndex: 10,
            wordIndex: 100,
            audioOffset: 50.0
        )

        positionTracker.onChapterChange(to: 2)

        let position = positionTracker.currentPosition
        XCTAssertEqual(position?.chapterIndex, 2)
        XCTAssertEqual(position?.paragraphIndex, 0)
        XCTAssertEqual(position?.wordIndex, 0)
        XCTAssertEqual(position?.audioOffset, 0, accuracy: 0.01)
    }

    // MARK: - Statistics Tests

    func testGetPositionStats() {
        positionTracker.startTracking(book: testBook)
        positionTracker.updatePosition(
            book: testBook,
            chapterIndex: 0,
            paragraphIndex: 0,
            wordIndex: 0,
            audioOffset: 0
        )
        positionTracker.forceSavePosition()

        let stats = positionTracker.getPositionStats(for: testBook)

        XCTAssertNotNil(stats)
        XCTAssertEqual(stats?.totalWords, 10000)
        XCTAssertEqual(stats?.chapterIndex, 0)
        XCTAssertEqual(stats?.paragraphIndex, 0)
    }

    func testGetPositionStatsWithoutSavedPosition() {
        let stats = positionTracker.getPositionStats(for: testBook)
        XCTAssertNil(stats)
    }

    // MARK: - Multiple Books Tests

    func testTrackingMultipleBooks() {
        // Create second book
        let context = coreDataStack.viewContext
        let book2 = BookEntity(
            context: context,
            title: "Second Book",
            author: "Another Author",
            totalWordCount: 5000
        )
        coreDataStack.saveContext()

        // Track first book
        positionTracker.startTracking(book: testBook)
        positionTracker.updatePosition(
            book: testBook,
            chapterIndex: 1,
            paragraphIndex: 2,
            wordIndex: 3,
            audioOffset: 4.5
        )
        positionTracker.forceSavePosition()
        positionTracker.stopTracking(saveFirst: false)

        // Track second book
        positionTracker.startTracking(book: book2)
        positionTracker.updatePosition(
            book: book2,
            chapterIndex: 5,
            paragraphIndex: 6,
            wordIndex: 7,
            audioOffset: 8.5
        )
        positionTracker.forceSavePosition()
        positionTracker.stopTracking(saveFirst: false)

        // Verify both positions saved independently
        let position1 = positionTracker.getSavedPosition(for: testBook)
        XCTAssertEqual(position1?.chapterIndex, 1)
        XCTAssertEqual(position1?.paragraphIndex, 2)

        let position2 = positionTracker.getSavedPosition(for: book2)
        XCTAssertEqual(position2?.chapterIndex, 5)
        XCTAssertEqual(position2?.paragraphIndex, 6)

        // Cleanup
        context.delete(book2)
        coreDataStack.saveContext()
    }

    // MARK: - Edge Cases

    func testUpdatePositionWithoutTracking() {
        // Should not crash
        positionTracker.updatePosition(
            book: testBook,
            chapterIndex: 0,
            paragraphIndex: 0,
            wordIndex: 0,
            audioOffset: 0
        )

        // Position should not be set
        XCTAssertNil(positionTracker.currentPosition)
    }

    func testUpdateAudioOffsetWithoutTracking() {
        // Should not crash
        positionTracker.updateAudioOffset(10.0)

        // Position should not be set
        XCTAssertNil(positionTracker.currentPosition)
    }

    func testResetPositionWithoutSavedPosition() {
        // Should not crash
        positionTracker.resetPosition(for: testBook)
    }

    // MARK: - Performance Tests

    func testPositionUpdatePerformance() {
        positionTracker.startTracking(book: testBook)

        measure {
            for i in 0..<100 {
                positionTracker.updatePosition(
                    book: testBook,
                    chapterIndex: Int32(i % 10),
                    paragraphIndex: Int32(i % 50),
                    wordIndex: Int32(i),
                    audioOffset: Double(i) * 0.1
                )
            }
        }
    }

    func testSavePositionPerformance() {
        positionTracker.startTracking(book: testBook)
        positionTracker.updatePosition(
            book: testBook,
            chapterIndex: 1,
            paragraphIndex: 5,
            wordIndex: 10,
            audioOffset: 5.5
        )

        measure {
            positionTracker.forceSavePosition()
        }
    }
}
