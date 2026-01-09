# EPUB Import & Processing

## Overview

Users import EPUB files from Files app, iCloud, or Dropbox. The app extracts metadata and text within 1-2 seconds, making the book immediately available for playback.

## Upload Flow

1. User taps "+" button on My Books screen
2. iOS file picker opens (supports Files, iCloud Drive, Dropbox)
3. User selects EPUB file
4. Processing indicator shows (1-2 seconds)
5. Book appears in library with cover and metadata
6. Background processing begins for TTS preparation

## EPUB Parsing

### Metadata Extraction
- **Title** - From `<dc:title>` in metadata
- **Author** - From `<dc:creator>`
- **Cover Image** - Extract from manifest, typically `cover.jpg` or `cover.png`
- **Description** - From `<dc:description>` (optional)
- **Publisher, ISBN** - Store but not critical for V1

### Content Extraction
- **Chapter Structure** - Parse NCX (Navigation Control for XML) or NAV (HTML5 navigation)
- **Paragraph Boundaries** - Preserve `<p>` tags for precise position tracking
- **Text Content** - Extract plain text with structural markers
- **Embedded Images** - Extract, store separately (display in companion view, skip in audio)

### Text Processing
- Remove HTML tags while preserving structure
- Normalize whitespace and line breaks
- Detect chapter headings (`<h1>`, `<h2>`, etc.)
- Split into paragraphs for granular TTS generation
- Calculate word counts at paragraph, chapter, and book level

## Data Model

```swift
Book {
  id: UUID
  title: String
  author: String
  coverImage: Data?
  description: String?
  importedAt: Date
  lastOpenedAt: Date

  chapters: [Chapter]
  totalWordCount: Int
  estimatedDuration: Duration  // Based on avg TTS speed
}

Chapter {
  id: UUID
  bookId: UUID
  index: Int
  title: String

  paragraphs: [Paragraph]
  wordCount: Int
  startWord: Int  // Global word index in book
}

Paragraph {
  id: UUID
  chapterId: UUID
  index: Int
  text: String
  wordCount: Int
  startWord: Int  // Global word index in book

  audioSegmentId: UUID?  // Links to cached audio
  audioStatus: enum { pending, generating, ready, failed }
}
```

## Performance Requirements

- **Parse time**: < 2 seconds for typical 300-page book
- **Memory usage**: Stream processing, don't load entire book into memory
- **Storage**: Store extracted text in Core Data, images in file system
- **Background work**: Embedding generation happens after book appears in library

## Error Handling

| Error | User Experience |
|-------|----------------|
| **Invalid EPUB** | "This doesn't appear to be a valid EPUB file" |
| **No text content** | "No readable text found in this book" |
| **Corrupted file** | "Unable to read this file. Try re-downloading." |
| **Missing metadata** | Use placeholder: "Unknown Title" / "Unknown Author" |
| **Missing cover** | Show generic book icon with color based on title hash |

## Supported EPUB Versions

- EPUB 2.0.1 (most common)
- EPUB 3.0+ (HTML5-based navigation)

## Not Supported (V1)

- **DRM-protected EPUBs** - Show error: "DRM-protected books not supported"
- **Fixed-layout EPUBs** - Children's books, comics (mostly images)
- **EPUB with heavy formatting** - Extract text only, ignore complex styling
- **Multi-language detection** - Assume single language per book

## Future Enhancements (V2+)

- **Import from URL** - Paste Project Gutenberg link, auto-download
- **Dropbox/Google Drive integration** - Browse cloud storage directly
- **Bulk import** - Select multiple EPUBs at once
- **Import history** - "Recently imported" quick access
- **Smart deduplication** - Detect if book already exists via content hash

## Related Specifications

- [tts-audio.md](tts-audio.md) - How extracted text becomes audio
- [playback-position.md](playback-position.md) - Word-level tracking using paragraph structure
- [ask-the-book.md](ask-the-book.md) - Embedding generation during import
