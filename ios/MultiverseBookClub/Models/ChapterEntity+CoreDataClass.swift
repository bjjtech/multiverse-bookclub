import Foundation
import CoreData

@objc(ChapterEntity)
public class ChapterEntity: NSManagedObject {

    /// Convenience initializer
    convenience init(
        context: NSManagedObjectContext,
        id: UUID = UUID(),
        index: Int32,
        title: String,
        wordCount: Int64 = 0,
        startWord: Int64 = 0,
        book: BookEntity
    ) {
        self.init(context: context)
        self.id = id
        self.index = index
        self.title = title
        self.wordCount = wordCount
        self.startWord = startWord
        self.book = book
    }

    /// Returns all paragraphs as an array
    var paragraphsArray: [ParagraphEntity] {
        return paragraphs?.array as? [ParagraphEntity] ?? []
    }

    /// Computed property for chapter progress
    var progressPercentage: Double {
        guard wordCount > 0 else { return 0 }

        // Calculate based on playback state if available
        guard let playbackState = book?.playbackState,
              playbackState.chapterIndex == index else {
            return 0
        }

        // Calculate progress within this chapter
        let paragraphsCompleted = paragraphsArray.prefix(Int(playbackState.paragraphIndex))
        let wordsCompleted = paragraphsCompleted.reduce(0) { $0 + $1.wordCount }

        return Double(wordsCompleted) / Double(wordCount) * 100
    }
}
