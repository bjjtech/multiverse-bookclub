import Foundation
import CoreData

extension AudioSegmentEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<AudioSegmentEntity> {
        return NSFetchRequest<AudioSegmentEntity>(entityName: "AudioSegment")
    }

    @NSManaged public var id: UUID
    @NSManaged public var paragraphId: UUID
    @NSManaged public var voiceId: String
    @NSManaged public var speed: Float
    @NSManaged public var filePath: String
    @NSManaged public var duration: Double
    @NSManaged public var generatedAt: Date
    @NSManaged public var lastAccessedAt: Date
    @NSManaged public var fileSize: Int64
    @NSManaged public var paragraph: ParagraphEntity?
}

extension AudioSegmentEntity: Identifiable {
}
