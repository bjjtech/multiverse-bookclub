import Foundation
import CoreData

/// Audio generation status for a paragraph
public enum AudioStatus: String {
    case pending = "pending"
    case generating = "generating"
    case ready = "ready"
    case failed = "failed"
}

@objc(ParagraphEntity)
public class ParagraphEntity: NSManagedObject {

    /// Convenience initializer
    convenience init(
        context: NSManagedObjectContext,
        id: UUID = UUID(),
        index: Int32,
        text: String,
        wordCount: Int64,
        startWord: Int64,
        chapter: ChapterEntity
    ) {
        self.init(context: context)
        self.id = id
        self.index = index
        self.text = text
        self.wordCount = wordCount
        self.startWord = startWord
        self.audioStatusRaw = AudioStatus.pending.rawValue
        self.chapter = chapter
    }

    /// Typed audio status property
    var audioStatus: AudioStatus {
        get {
            return AudioStatus(rawValue: audioStatusRaw) ?? .pending
        }
        set {
            audioStatusRaw = newValue.rawValue
        }
    }

    /// Check if audio is cached and ready
    var hasAudio: Bool {
        return audioStatus == .ready && audioSegment != nil
    }

    /// Get the cached audio file path if available
    var audioFilePath: String? {
        guard hasAudio else { return nil }
        return audioSegment?.filePath
    }

    /// Computed property to get the book this paragraph belongs to
    var book: BookEntity? {
        return chapter?.book
    }
}
