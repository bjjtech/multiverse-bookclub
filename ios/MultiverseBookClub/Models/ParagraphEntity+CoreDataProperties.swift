import Foundation
import CoreData

extension ParagraphEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<ParagraphEntity> {
        return NSFetchRequest<ParagraphEntity>(entityName: "Paragraph")
    }

    @NSManaged public var id: UUID
    @NSManaged public var index: Int32
    @NSManaged public var text: String
    @NSManaged public var wordCount: Int64
    @NSManaged public var startWord: Int64
    @NSManaged public var audioStatusRaw: String
    @NSManaged public var chapter: ChapterEntity?
    @NSManaged public var audioSegment: AudioSegmentEntity?
}

extension ParagraphEntity: Identifiable {
}
