import Foundation
import SwiftUI
import Combine

/// Progress information for EPUB import
struct ImportProgress {
    let phase: ImportPhase
    let progress: Double // 0.0 to 1.0
    let message: String

    enum ImportPhase {
        case parsing
        case extractingMetadata
        case extractingChapters
        case processingContent
        case savingToDatabase
        case completed
        case failed
    }
}

/// High-level service for importing EPUB files into the app
@MainActor
class EPUBImporter: ObservableObject {

    // MARK: - Published Properties

    @Published var currentProgress: ImportProgress?
    @Published var isImporting = false

    // MARK: - Private Properties

    private let coreDataStack: CoreDataStack

    // MARK: - Initialization

    init(coreDataStack: CoreDataStack = .shared) {
        self.coreDataStack = coreDataStack
    }

    // MARK: - Public API

    /// Imports an EPUB file from the given URL
    /// - Parameter url: The file URL of the EPUB to import
    /// - Returns: The imported Book object
    func importEPUB(from url: URL) async throws -> Book {
        isImporting = true
        defer { isImporting = false }

        do {
            // Phase 1: Parse EPUB
            updateProgress(.parsing, 0.1, "Opening EPUB file...")
            let parser = EPUBParser(fileURL: url)

            // Phase 2: Extract metadata
            updateProgress(.extractingMetadata, 0.2, "Reading book information...")
            let metadata = try await parser.parseMetadata()

            // Phase 3: Extract chapters
            updateProgress(.extractingChapters, 0.4, "Loading chapters...")
            let chapters = try await parser.parseChapters()

            // Phase 4: Process content
            updateProgress(.processingContent, 0.5, "Processing content...")

            var allParagraphs: [EPUBParagraph] = []
            let chapterCount = Double(chapters.count)

            for (index, chapter) in chapters.enumerated() {
                let paragraphs = try await parser.parseParagraphs(for: chapter)
                allParagraphs.append(contentsOf: paragraphs)

                let progress = 0.5 + (Double(index + 1) / chapterCount) * 0.3
                updateProgress(.processingContent, progress, "Processing chapter \(index + 1) of \(chapters.count)...")
            }

            // Phase 5: Save to Core Data (placeholder - will be implemented in A2)
            updateProgress(.savingToDatabase, 0.9, "Saving book...")

            // Copy EPUB file to documents directory
            let documentsURL = try FileManager.default.url(
                for: .documentDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true
            )

            let bookFileName = "\(UUID().uuidString).epub"
            let destinationURL = documentsURL.appendingPathComponent(bookFileName)

            // Copy file if it's not already in documents
            if url.startAccessingSecurityScopedResource() {
                defer { url.stopAccessingSecurityScopedResource() }
                try FileManager.default.copyItem(at: url, to: destinationURL)
            }

            // Create Book object
            let book = Book(
                id: UUID(),
                title: metadata.title,
                author: metadata.author,
                coverImageData: nil, // Will extract cover in future enhancement
                filePath: destinationURL,
                dateAdded: Date()
            )

            // Phase 6: Complete
            updateProgress(.completed, 1.0, "Import complete!")

            // Clear progress after a brief delay
            try? await Task.sleep(for: .milliseconds(500))
            currentProgress = nil

            return book

        } catch let error as EPUBParserError {
            updateProgress(.failed, 0.0, error.localizedDescription)
            throw error
        } catch {
            updateProgress(.failed, 0.0, "An unexpected error occurred: \(error.localizedDescription)")
            throw error
        }
    }

    /// Validates that a file is a valid EPUB
    /// - Parameter url: The file URL to validate
    /// - Returns: True if the file appears to be a valid EPUB
    func validateEPUB(at url: URL) async -> Bool {
        do {
            let parser = EPUBParser(fileURL: url)
            _ = try await parser.parseMetadata()
            return true
        } catch {
            return false
        }
    }

    // MARK: - Private Methods

    private func updateProgress(_ phase: ImportProgress.ImportPhase, _ progress: Double, _ message: String) {
        currentProgress = ImportProgress(phase: phase, progress: progress, message: message)
    }
}

// MARK: - Import Result

/// Result of an EPUB import operation
struct ImportResult {
    let book: Book
    let metadata: EPUBMetadata
    let chapterCount: Int
    let paragraphCount: Int
    let totalWords: Int
}
