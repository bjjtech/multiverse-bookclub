import Foundation
import ZIPFoundation

/// Errors that can occur during EPUB parsing
enum EPUBParserError: LocalizedError {
    case invalidFile
    case missingContainer
    case missingOPF
    case invalidMetadata
    case invalidStructure
    case unzipFailed
    case parsingFailed(String)

    var errorDescription: String? {
        switch self {
        case .invalidFile:
            return "The file is not a valid EPUB"
        case .missingContainer:
            return "Missing container.xml file"
        case .missingOPF:
            return "Missing OPF (package) file"
        case .invalidMetadata:
            return "Invalid or missing metadata"
        case .invalidStructure:
            return "Invalid EPUB structure"
        case .unzipFailed:
            return "Failed to extract EPUB contents"
        case .parsingFailed(let detail):
            return "Parsing failed: \(detail)"
        }
    }
}

/// Parses EPUB files and extracts metadata, structure, and content
class EPUBParser {

    // MARK: - Properties

    private let fileURL: URL
    private var tempDirectory: URL?
    private var opfPath: String?
    private var opfDirectory: String?

    // MARK: - Initialization

    init(fileURL: URL) {
        self.fileURL = fileURL
    }

    // MARK: - Public API

    /// Parses the EPUB and returns metadata
    func parseMetadata() async throws -> EPUBMetadata {
        try await unzipEPUB()
        try await findOPFPath()
        let metadata = try await extractMetadata()
        cleanup()
        return metadata
    }

    /// Parses the EPUB and returns the table of contents
    func parseTableOfContents() async throws -> [TOCItem] {
        try await unzipEPUB()
        try await findOPFPath()
        let toc = try await extractTableOfContents()
        cleanup()
        return toc
    }

    /// Parses the EPUB and returns chapters with content
    func parseChapters() async throws -> [EPUBChapter] {
        try await unzipEPUB()
        try await findOPFPath()
        let chapters = try await extractChapters()
        cleanup()
        return chapters
    }

    /// Parses a chapter and splits it into paragraphs
    func parseParagraphs(for chapter: EPUBChapter) async throws -> [EPUBParagraph] {
        guard let tempDir = tempDirectory else {
            throw EPUBParserError.invalidStructure
        }

        let chapterPath = resolveHref(chapter.href)
        let chapterURL = tempDir.appendingPathComponent(chapterPath)

        guard FileManager.default.fileExists(atPath: chapterURL.path) else {
            throw EPUBParserError.parsingFailed("Chapter file not found: \(chapterPath)")
        }

        let content = try String(contentsOf: chapterURL, encoding: .utf8)
        return try await splitIntoParagraphs(content: content, chapterId: chapter.id)
    }

    // MARK: - Unzipping

    private func unzipEPUB() async throws {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            throw EPUBParserError.invalidFile
        }

        // Create temporary directory
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)

        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        self.tempDirectory = tempDir

        // Unzip EPUB
        do {
            try FileManager.default.unzipItem(at: fileURL, to: tempDir)
        } catch {
            throw EPUBParserError.unzipFailed
        }
    }

    // MARK: - Container Parsing

    private func findOPFPath() async throws {
        guard let tempDir = tempDirectory else {
            throw EPUBParserError.invalidStructure
        }

        let containerURL = tempDir.appendingPathComponent("META-INF/container.xml")

        guard FileManager.default.fileExists(atPath: containerURL.path) else {
            throw EPUBParserError.missingContainer
        }

        let containerXML = try String(contentsOf: containerURL, encoding: .utf8)

        // Parse container.xml to find OPF path
        let parser = XMLContainerParser()
        try parser.parse(containerXML)

        guard let opfPath = parser.opfPath else {
            throw EPUBParserError.missingOPF
        }

        self.opfPath = opfPath
        self.opfDirectory = (opfPath as NSString).deletingLastPathComponent
    }

    // MARK: - Metadata Extraction

    private func extractMetadata() async throws -> EPUBMetadata {
        guard let tempDir = tempDirectory, let opfPath = opfPath else {
            throw EPUBParserError.invalidStructure
        }

        let opfURL = tempDir.appendingPathComponent(opfPath)
        let opfXML = try String(contentsOf: opfURL, encoding: .utf8)

        let parser = XMLOPFParser()
        try parser.parse(opfXML)

        return EPUBMetadata(
            title: parser.title ?? "Unknown",
            author: parser.author ?? "Unknown",
            publisher: parser.publisher,
            language: parser.language,
            identifier: parser.identifier,
            coverImagePath: parser.coverImagePath,
            publicationDate: parser.date
        )
    }

    // MARK: - Table of Contents Extraction

    private func extractTableOfContents() async throws -> [TOCItem] {
        guard let tempDir = tempDirectory, let opfDir = opfDirectory else {
            throw EPUBParserError.invalidStructure
        }

        // Try NCX first (EPUB 2)
        let ncxFiles = try FileManager.default.contentsOfDirectory(
            at: tempDir.appendingPathComponent(opfDir),
            includingPropertiesForKeys: nil
        ).filter { $0.pathExtension == "ncx" }

        if let ncxFile = ncxFiles.first {
            let ncxXML = try String(contentsOf: ncxFile, encoding: .utf8)
            let parser = XMLNCXParser()
            try parser.parse(ncxXML)
            return parser.tocItems
        }

        // Try NAV (EPUB 3) - simplified implementation
        return []
    }

    // MARK: - Chapter Extraction

    private func extractChapters() async throws -> [EPUBChapter] {
        guard let tempDir = tempDirectory, let opfPath = opfPath else {
            throw EPUBParserError.invalidStructure
        }

        let opfURL = tempDir.appendingPathComponent(opfPath)
        let opfXML = try String(contentsOf: opfURL, encoding: .utf8)

        let parser = XMLOPFParser()
        try parser.parse(opfXML)

        return parser.chapters
    }

    // MARK: - Paragraph Splitting

    private func splitIntoParagraphs(content: String, chapterId: String) async throws -> [EPUBParagraph] {
        // Remove HTML tags and extract text
        let plainText = content.stripHTMLTags()

        // Split by paragraph markers
        let paragraphTexts = plainText
            .components(separatedBy: "\n\n")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        var paragraphs: [EPUBParagraph] = []

        for (index, text) in paragraphTexts.enumerated() {
            let wordCount = text.split(separator: " ").count

            let paragraph = EPUBParagraph(
                id: UUID(),
                chapterId: chapterId,
                content: text,
                wordCount: wordCount,
                orderInChapter: index
            )

            paragraphs.append(paragraph)
        }

        return paragraphs
    }

    // MARK: - Utilities

    private func resolveHref(_ href: String) -> String {
        guard let opfDir = opfDirectory else { return href }

        if opfDir.isEmpty || opfDir == "." {
            return href
        }

        return "\(opfDir)/\(href)"
    }

    // MARK: - Cleanup

    private func cleanup() {
        guard let tempDir = tempDirectory else { return }

        try? FileManager.default.removeItem(at: tempDir)
        self.tempDirectory = nil
    }

    deinit {
        cleanup()
    }
}

// MARK: - String Extensions

extension String {
    func stripHTMLTags() -> String {
        // Remove HTML tags using regex
        let pattern = "<[^>]+>"
        guard let regex = try? NSRegularExpression(pattern: pattern, options: []) else {
            return self
        }

        let range = NSRange(self.startIndex..., in: self)
        var result = regex.stringByReplacingMatches(
            in: self,
            options: [],
            range: range,
            withTemplate: ""
        )

        // Decode HTML entities
        result = result
            .replacingOccurrences(of: "&nbsp;", with: " ")
            .replacingOccurrences(of: "&amp;", with: "&")
            .replacingOccurrences(of: "&lt;", with: "<")
            .replacingOccurrences(of: "&gt;", with: ">")
            .replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&#39;", with: "'")

        // Clean up multiple spaces and newlines
        result = result
            .replacingOccurrences(of: "[ \t]+", with: " ", options: .regularExpression)
            .replacingOccurrences(of: "\n+", with: "\n\n", options: .regularExpression)

        return result.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
