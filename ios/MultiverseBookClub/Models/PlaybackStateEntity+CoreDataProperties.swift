import Foundation
import CoreData

extension PlaybackStateEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<PlaybackStateEntity> {
        return NSFetchRequest<PlaybackStateEntity>(entityName: "PlaybackState")
    }

    @NSManaged public var chapterIndex: Int32
    @NSManaged public var paragraphIndex: Int32
    @NSManaged public var wordIndex: Int32
    @NSManaged public var audioOffset: Double
    @NSManaged public var playbackSpeed: Float
    @NSManaged public var voiceId: String
    @NSManaged public var updatedAt: Date
    @NSManaged public var book: BookEntity?
}

extension PlaybackStateEntity: Identifiable {
}
