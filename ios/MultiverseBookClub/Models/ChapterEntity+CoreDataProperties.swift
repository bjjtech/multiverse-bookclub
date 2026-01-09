import Foundation
import CoreData

extension ChapterEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<ChapterEntity> {
        return NSFetchRequest<ChapterEntity>(entityName: "Chapter")
    }

    @NSManaged public var id: UUID
    @NSManaged public var index: Int32
    @NSManaged public var title: String
    @NSManaged public var wordCount: Int64
    @NSManaged public var startWord: Int64
    @NSManaged public var book: BookEntity?
    @NSManaged public var paragraphs: NSOrderedSet?
}

// MARK: Generated accessors for paragraphs
extension ChapterEntity {

    @objc(insertObject:inParagraphsAtIndex:)
    @NSManaged public func insertIntoParagraphs(_ value: ParagraphEntity, at idx: Int)

    @objc(removeObjectFromParagraphsAtIndex:)
    @NSManaged public func removeFromParagraphs(at idx: Int)

    @objc(insertParagraphs:atIndexes:)
    @NSManaged public func insertIntoParagraphs(_ values: [ParagraphEntity], at indexes: NSIndexSet)

    @objc(removeParagraphsAtIndexes:)
    @NSManaged public func removeFromParagraphs(at indexes: NSIndexSet)

    @objc(replaceObjectInParagraphsAtIndex:withObject:)
    @NSManaged public func replaceParagraphs(at idx: Int, with value: ParagraphEntity)

    @objc(replaceParagraphsAtIndexes:withParagraphs:)
    @NSManaged public func replaceParagraphs(at indexes: NSIndexSet, with values: [ParagraphEntity])

    @objc(addParagraphsObject:)
    @NSManaged public func addToParagraphs(_ value: ParagraphEntity)

    @objc(removeParagraphsObject:)
    @NSManaged public func removeFromParagraphs(_ value: ParagraphEntity)

    @objc(addParagraphs:)
    @NSManaged public func addToParagraphs(_ values: NSOrderedSet)

    @objc(removeParagraphs:)
    @NSManaged public func removeFromParagraphs(_ values: NSOrderedSet)
}

extension ChapterEntity: Identifiable {
}
