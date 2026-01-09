import Foundation
import CoreData

@objc(PlaybackStateEntity)
public class PlaybackStateEntity: NSManagedObject {

    /// Convenience initializer
    convenience init(
        context: NSManagedObjectContext,
        book: BookEntity,
        chapterIndex: Int32 = 0,
        paragraphIndex: Int32 = 0,
        wordIndex: Int32 = 0,
        audioOffset: Double = 0,
        playbackSpeed: Float = 1.0,
        voiceId: String = "nova"
    ) {
        self.init(context: context)
        self.book = book
        self.chapterIndex = chapterIndex
        self.paragraphIndex = paragraphIndex
        self.wordIndex = wordIndex
        self.audioOffset = audioOffset
        self.playbackSpeed = playbackSpeed
        self.voiceId = voiceId
        self.updatedAt = Date()
    }

    /// Update the playback position
    func updatePosition(
        chapterIndex: Int32,
        paragraphIndex: Int32,
        wordIndex: Int32,
        audioOffset: Double
    ) {
        self.chapterIndex = chapterIndex
        self.paragraphIndex = paragraphIndex
        self.wordIndex = wordIndex
        self.audioOffset = audioOffset
        self.updatedAt = Date()
    }

    /// Update just the audio offset (for fine-grained tracking)
    func updateAudioOffset(_ offset: Double) {
        self.audioOffset = offset
        self.updatedAt = Date()
    }

    /// Update playback speed
    func updatePlaybackSpeed(_ speed: Float) {
        self.playbackSpeed = speed
        self.updatedAt = Date()
    }

    /// Update voice
    func updateVoice(_ voice: String) {
        self.voiceId = voice
        self.updatedAt = Date()
    }

    /// Computed property for current word index in the entire book
    var currentWordIndex: Int64 {
        guard let book = book else { return 0 }

        var totalWords: Int64 = 0

        // Get chapters as array
        let chaptersArray = book.chapters?.array as? [ChapterEntity] ?? []

        // Sum up words from all chapters before the current one
        for chapter in chaptersArray where chapter.index < chapterIndex {
            totalWords += chapter.wordCount
        }

        // Add words from paragraphs in the current chapter before current paragraph
        if let currentChapter = chaptersArray.first(where: { $0.index == chapterIndex }) {
            let paragraphsArray = currentChapter.paragraphs?.array as? [ParagraphEntity] ?? []
            for paragraph in paragraphsArray where paragraph.index < paragraphIndex {
                totalWords += paragraph.wordCount
            }

            // Add the word index within the current paragraph
            if let currentParagraph = paragraphsArray.first(where: { $0.index == paragraphIndex }) {
                totalWords += Int64(wordIndex)
            }
        }

        return totalWords
    }

    /// Reset position to the beginning
    func reset() {
        self.chapterIndex = 0
        self.paragraphIndex = 0
        self.wordIndex = 0
        self.audioOffset = 0
        self.updatedAt = Date()
    }
}
