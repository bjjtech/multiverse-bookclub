import XCTest
@testable import MultiverseBookClub

final class EPUBParserTests: XCTestCase {

    // MARK: - Container XML Parsing Tests

    func testContainerXMLParsing() throws {
        let containerXML = """
        <?xml version="1.0" encoding="UTF-8"?>
        <container version="1.0" xmlns="urn:oasis:names:tc:opendocument:xmlns:container">
            <rootfiles>
                <rootfile full-path="OEBPS/content.opf" media-type="application/oebps-package+xml"/>
            </rootfiles>
        </container>
        """

        let parser = XMLContainerParser()
        try parser.parse(containerXML)

        XCTAssertEqual(parser.opfPath, "OEBPS/content.opf")
    }

    // MARK: - OPF Parsing Tests

    func testOPFMetadataParsing() throws {
        let opfXML = """
        <?xml version="1.0" encoding="UTF-8"?>
        <package xmlns="http://www.idpf.org/2007/opf" version="3.0" unique-identifier="uid">
            <metadata xmlns:dc="http://purl.org/dc/elements/1.1/">
                <dc:title>1984</dc:title>
                <dc:creator>George Orwell</dc:creator>
                <dc:publisher>Penguin Books</dc:publisher>
                <dc:language>en</dc:language>
                <dc:identifier id="uid">urn:isbn:9780141036144</dc:identifier>
                <dc:date>1949-06-08</dc:date>
            </metadata>
            <manifest>
                <item id="ncx" href="toc.ncx" media-type="application/x-dtbncx+xml"/>
                <item id="ch1" href="chapter1.xhtml" media-type="application/xhtml+xml"/>
                <item id="ch2" href="chapter2.xhtml" media-type="application/xhtml+xml"/>
            </manifest>
            <spine toc="ncx">
                <itemref idref="ch1"/>
                <itemref idref="ch2"/>
            </spine>
        </package>
        """

        let parser = XMLOPFParser()
        try parser.parse(opfXML)

        XCTAssertEqual(parser.title, "1984")
        XCTAssertEqual(parser.author, "George Orwell")
        XCTAssertEqual(parser.publisher, "Penguin Books")
        XCTAssertEqual(parser.language, "en")
        XCTAssertEqual(parser.identifier, "urn:isbn:9780141036144")
        XCTAssertEqual(parser.chapters.count, 2)
        XCTAssertEqual(parser.chapters[0].href, "chapter1.xhtml")
        XCTAssertEqual(parser.chapters[1].href, "chapter2.xhtml")
    }

    // MARK: - NCX Parsing Tests

    func testNCXTableOfContentsParsing() throws {
        let ncxXML = """
        <?xml version="1.0" encoding="UTF-8"?>
        <ncx xmlns="http://www.daisy.org/z3986/2005/ncx/" version="2005-1">
            <navMap>
                <navPoint id="ch1" playOrder="1">
                    <navLabel>
                        <text>Part One</text>
                    </navLabel>
                    <content src="chapter1.xhtml"/>
                </navPoint>
                <navPoint id="ch2" playOrder="2">
                    <navLabel>
                        <text>Part Two</text>
                    </navLabel>
                    <content src="chapter2.xhtml"/>
                </navPoint>
            </navMap>
        </ncx>
        """

        let parser = XMLNCXParser()
        try parser.parse(ncxXML)

        XCTAssertEqual(parser.tocItems.count, 2)
        XCTAssertEqual(parser.tocItems[0].title, "Part One")
        XCTAssertEqual(parser.tocItems[0].href, "chapter1.xhtml")
        XCTAssertEqual(parser.tocItems[1].title, "Part Two")
        XCTAssertEqual(parser.tocItems[1].href, "chapter2.xhtml")
    }

    // MARK: - HTML Stripping Tests

    func testHTMLTagStripping() {
        let html = """
        <html>
            <body>
                <p>This is a <strong>test</strong> paragraph.</p>
                <p>Another paragraph with <em>emphasis</em>.</p>
            </body>
        </html>
        """

        let stripped = html.stripHTMLTags()

        XCTAssertFalse(stripped.contains("<"))
        XCTAssertFalse(stripped.contains(">"))
        XCTAssertTrue(stripped.contains("test"))
        XCTAssertTrue(stripped.contains("emphasis"))
    }

    func testHTMLEntityDecoding() {
        let html = "Testing &amp; &quot;entities&quot; &lt;here&gt;"
        let decoded = html.stripHTMLTags()

        XCTAssertTrue(decoded.contains("&"))
        XCTAssertTrue(decoded.contains("\""))
        XCTAssertTrue(decoded.contains("<"))
        XCTAssertTrue(decoded.contains(">"))
    }

    // MARK: - Paragraph Splitting Tests

    func testParagraphWordCount() {
        let text = "This is a test paragraph with ten words in it total."
        let words = text.split(separator: " ")

        XCTAssertEqual(words.count, 11)
    }

    // MARK: - Error Handling Tests

    func testInvalidContainerXML() {
        let invalidXML = "<invalid>not a container</invalid>"
        let parser = XMLContainerParser()

        XCTAssertThrowsError(try parser.parse(invalidXML))
    }

    func testMalformedOPFXML() {
        let malformedXML = "<package><metadata></package>"
        let parser = XMLOPFParser()

        XCTAssertThrowsError(try parser.parse(malformedXML))
    }

    // MARK: - EPUBMetadata Tests

    func testEPUBMetadataCreation() {
        let metadata = EPUBMetadata(
            title: "Test Book",
            author: "Test Author",
            publisher: "Test Publisher",
            language: "en",
            identifier: "test-123",
            coverImagePath: "cover.jpg",
            publicationDate: Date()
        )

        XCTAssertEqual(metadata.title, "Test Book")
        XCTAssertEqual(metadata.author, "Test Author")
        XCTAssertNotNil(metadata.publicationDate)
    }

    // MARK: - EPUBChapter Tests

    func testEPUBChapterCreation() {
        let chapter = EPUBChapter(
            id: "ch1",
            title: "Chapter 1",
            href: "chapter1.xhtml",
            order: 0
        )

        XCTAssertEqual(chapter.id, "ch1")
        XCTAssertEqual(chapter.title, "Chapter 1")
        XCTAssertEqual(chapter.order, 0)
    }

    // MARK: - EPUBParagraph Tests

    func testEPUBParagraphCreation() {
        let paragraph = EPUBParagraph(
            id: UUID(),
            chapterId: "ch1",
            content: "This is a test paragraph with seven words.",
            wordCount: 7,
            orderInChapter: 0
        )

        XCTAssertEqual(paragraph.chapterId, "ch1")
        XCTAssertEqual(paragraph.wordCount, 7)
        XCTAssertEqual(paragraph.orderInChapter, 0)
    }

    // MARK: - Integration Tests

    func testCompleteEPUBWorkflow() async throws {
        // This test would require a sample EPUB file
        // For now, we validate that the parser can be initialized
        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("test.epub")

        let parser = EPUBParser(fileURL: tempURL)
        XCTAssertNotNil(parser)
    }
}
