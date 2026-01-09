import Foundation

/// Represents a book in the library
struct Book: Identifiable {
    let id: UUID
    let title: String
    let author: String
    let coverImageData: Data?
    let filePath: URL
    let dateAdded: Date
}
