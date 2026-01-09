import Foundation

/// Metadata extracted from an EPUB file
struct EPUBMetadata {
    let title: String
    let author: String
    let publisher: String?
    let language: String?
    let identifier: String?
    let coverImagePath: String?
    let publicationDate: Date?
}

/// Represents a chapter in an EPUB
struct EPUBChapter: Identifiable {
    let id: String
    let title: String
    let href: String
    let order: Int
}

/// Represents a paragraph within a chapter
struct EPUBParagraph: Identifiable {
    let id: UUID
    let chapterId: String
    let content: String
    let wordCount: Int
    let orderInChapter: Int
}

/// Table of Contents entry
struct TOCItem: Identifiable {
    let id: String
    let title: String
    let href: String
    let playOrder: Int
    let children: [TOCItem]
}
