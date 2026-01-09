import Foundation
import CoreData

@objc(BookEntity)
public class BookEntity: NSManagedObject {

    /// Convenience initializer
    convenience init(
        context: NSManagedObjectContext,
        id: UUID = UUID(),
        title: String,
        author: String,
        coverImage: Data? = nil,
        totalWordCount: Int64 = 0,
        estimatedDuration: Double = 0
    ) {
        self.init(context: context)
        self.id = id
        self.title = title
        self.author = author
        self.coverImage = coverImage
        self.totalWordCount = totalWordCount
        self.estimatedDuration = estimatedDuration
        self.importedAt = Date()
    }

    /// Computed property for progress percentage
    var progressPercentage: Double {
        guard totalWordCount > 0 else { return 0 }
        guard let playbackState = playbackState else { return 0 }

        let currentWord = playbackState.currentWordIndex
        return Double(currentWord) / Double(totalWordCount) * 100
    }

    /// Computed property for estimated time remaining
    var estimatedTimeRemaining: TimeInterval {
        guard let playbackState = playbackState else { return estimatedDuration }

        let progress = progressPercentage / 100.0
        let elapsed = estimatedDuration * progress
        return estimatedDuration - elapsed
    }
}
