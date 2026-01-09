import Foundation

// MARK: - Container XML Parser

/// Parses META-INF/container.xml to find the OPF file path
class XMLContainerParser: NSObject, XMLParserDelegate {
    var opfPath: String?
    private var currentElement = ""

    func parse(_ xmlString: String) throws {
        guard let data = xmlString.data(using: .utf8) else {
            throw EPUBParserError.parsingFailed("Invalid XML encoding")
        }

        let parser = XMLParser(data: data)
        parser.delegate = self
        parser.shouldProcessNamespaces = false
        parser.shouldReportNamespacePrefixes = false

        if !parser.parse() {
            throw EPUBParserError.parsingFailed("Container XML parsing failed")
        }
    }

    func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String : String] = [:]) {
        if elementName == "rootfile" {
            opfPath = attributeDict["full-path"]
        }
    }
}

// MARK: - OPF XML Parser

/// Parses the OPF (Open Package Format) file for metadata and spine
class XMLOPFParser: NSObject, XMLParserDelegate {
    // Metadata
    var title: String?
    var author: String?
    var publisher: String?
    var language: String?
    var identifier: String?
    var date: Date?
    var coverImagePath: String?

    // Structure
    var chapters: [EPUBChapter] = []
    private var manifestItems: [String: String] = [:] // id -> href
    private var spineItems: [String] = [] // ordered list of idref

    // Parsing state
    private var currentElement = ""
    private var currentText = ""
    private var insideMetadata = false
    private var insideManifest = false
    private var insideSpine = false

    func parse(_ xmlString: String) throws {
        guard let data = xmlString.data(using: .utf8) else {
            throw EPUBParserError.parsingFailed("Invalid XML encoding")
        }

        let parser = XMLParser(data: data)
        parser.delegate = self
        parser.shouldProcessNamespaces = true
        parser.shouldReportNamespacePrefixes = false

        if !parser.parse() {
            throw EPUBParserError.parsingFailed("OPF XML parsing failed")
        }

        // Build chapters from spine and manifest
        buildChapters()
    }

    func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String : String] = [:]) {
        currentElement = elementName
        currentText = ""

        switch elementName {
        case "metadata":
            insideMetadata = true
        case "manifest":
            insideManifest = true
        case "spine":
            insideSpine = true
        case "item" where insideManifest:
            if let id = attributeDict["id"], let href = attributeDict["href"] {
                manifestItems[id] = href
            }
        case "itemref" where insideSpine:
            if let idref = attributeDict["idref"] {
                spineItems.append(idref)
            }
        case "meta" where insideMetadata:
            if attributeDict["name"] == "cover", let content = attributeDict["content"] {
                coverImagePath = manifestItems[content]
            }
        default:
            break
        }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        currentText += string
    }

    func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?) {
        let text = currentText.trimmingCharacters(in: .whitespacesAndNewlines)

        if insideMetadata {
            switch elementName {
            case "title", "dc:title":
                if title == nil { title = text }
            case "creator", "dc:creator":
                if author == nil { author = text }
            case "publisher", "dc:publisher":
                if publisher == nil { publisher = text }
            case "language", "dc:language":
                if language == nil { language = text }
            case "identifier", "dc:identifier":
                if identifier == nil { identifier = text }
            case "date", "dc:date":
                if date == nil {
                    date = ISO8601DateFormatter().date(from: text)
                }
            case "metadata":
                insideMetadata = false
            default:
                break
            }
        }

        switch elementName {
        case "manifest":
            insideManifest = false
        case "spine":
            insideSpine = false
        default:
            break
        }

        currentText = ""
    }

    private func buildChapters() {
        for (index, idref) in spineItems.enumerated() {
            guard let href = manifestItems[idref] else { continue }

            // Remove any fragment identifier (#something)
            let cleanHref = href.components(separatedBy: "#").first ?? href

            let chapter = EPUBChapter(
                id: idref,
                title: "Chapter \(index + 1)", // Will be replaced with TOC titles
                href: cleanHref,
                order: index
            )

            chapters.append(chapter)
        }
    }
}

// MARK: - NCX XML Parser

/// Parses NCX (Navigation Control file for XML) for table of contents
class XMLNCXParser: NSObject, XMLParserDelegate {
    var tocItems: [TOCItem] = []

    private var navStack: [NavPoint] = []
    private var currentNavPoint: NavPoint?
    private var currentElement = ""
    private var currentText = ""
    private var insideNavLabel = false
    private var insideContent = false

    private struct NavPoint {
        var id: String
        var playOrder: Int
        var title: String = ""
        var href: String = ""
        var children: [TOCItem] = []
    }

    func parse(_ xmlString: String) throws {
        guard let data = xmlString.data(using: .utf8) else {
            throw EPUBParserError.parsingFailed("Invalid XML encoding")
        }

        let parser = XMLParser(data: data)
        parser.delegate = self
        parser.shouldProcessNamespaces = false
        parser.shouldReportNamespacePrefixes = false

        if !parser.parse() {
            throw EPUBParserError.parsingFailed("NCX XML parsing failed")
        }
    }

    func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String : String] = [:]) {
        currentElement = elementName
        currentText = ""

        switch elementName {
        case "navPoint":
            let id = attributeDict["id"] ?? UUID().uuidString
            let playOrder = Int(attributeDict["playOrder"] ?? "0") ?? 0
            currentNavPoint = NavPoint(id: id, playOrder: playOrder)
        case "navLabel":
            insideNavLabel = true
        case "content":
            insideContent = true
            if let href = attributeDict["src"] {
                currentNavPoint?.href = href
            }
        default:
            break
        }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        currentText += string
    }

    func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?) {
        let text = currentText.trimmingCharacters(in: .whitespacesAndNewlines)

        switch elementName {
        case "text" where insideNavLabel:
            currentNavPoint?.title = text
        case "navLabel":
            insideNavLabel = false
        case "content":
            insideContent = false
        case "navPoint":
            if var navPoint = currentNavPoint {
                let tocItem = TOCItem(
                    id: navPoint.id,
                    title: navPoint.title,
                    href: navPoint.href,
                    playOrder: navPoint.playOrder,
                    children: navPoint.children
                )

                if let parent = navStack.last {
                    navStack[navStack.count - 1].children.append(tocItem)
                } else {
                    tocItems.append(tocItem)
                }
            }
            currentNavPoint = nil
        default:
            break
        }

        currentText = ""
    }
}
