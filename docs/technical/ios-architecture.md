# iOS App Architecture

This document outlines the technical structure for the Multiverse Book Club iOS application.

## App Structure

```
MultiverseBookClub/
├── App/
│   ├── MultiverseBookClubApp.swift
│   └── AppDelegate.swift
├── Features/
│   ├── Library/
│   │   ├── LibraryView.swift
│   │   ├── LibraryViewModel.swift
│   │   └── BookCardView.swift
│   ├── Import/
│   │   ├── EPUBImporter.swift
│   │   ├── EPUBParser.swift
│   │   └── ImportProgressView.swift
│   ├── Player/
│   │   ├── PlayerView.swift
│   │   ├── PlayerViewModel.swift
│   │   ├── AudioQueueManager.swift
│   │   ├── PlaybackController.swift
│   │   └── NowPlayingManager.swift  // Lock screen controls
│   ├── AskBook/
│   │   ├── AskBookView.swift
│   │   ├── AskBookViewModel.swift
│   │   ├── EmbeddingService.swift
│   │   └── VectorSearch.swift
│   └── Settings/
│       ├── SettingsView.swift
│       └── VoiceSelectionView.swift
├── Services/
│   ├── TTSService.swift          // OpenAI TTS integration
│   ├── ClaudeService.swift       // Claude API integration
│   ├── EmbeddingService.swift    // OpenAI embeddings
│   ├── AudioCacheManager.swift   // Local audio storage
│   └── SyncService.swift         // iCloud sync
├── Models/
│   ├── Book.swift
│   ├── Chapter.swift
│   ├── Paragraph.swift
│   ├── AudioSegment.swift
│   ├── PlaybackState.swift
│   └── Conversation.swift
├── Persistence/
│   ├── CoreDataStack.swift
│   ├── MultiverseBookClub.xcdatamodeld
│   └── CloudKitSync.swift
└── Utilities/
    ├── EPUBKit/              // EPUB parsing utilities
    ├── AudioPlayer/          // AVFoundation wrapper
    └── Extensions/
```

## Key Dependencies

### Third-Party Libraries

- **EPUBKit** or **FolioReaderKit**: EPUB parsing and chapter extraction
- **AVFoundation**: Audio playback and lock screen controls
- **Core Data + CloudKit**: Local persistence and cross-device sync
- **KeychainAccess**: Secure API key storage
- **Accelerate**: Vector similarity search (for embeddings)

### iOS Frameworks

- **SwiftUI**: Primary UI framework
- **Combine**: Reactive programming for state management
- **AVFoundation**: Audio playback
- **MediaPlayer**: Lock screen controls (MPNowPlayingInfoCenter)
- **CoreData**: Local data persistence
- **CloudKit**: Cross-device sync
- **Network**: Connectivity monitoring

## Architecture Pattern

### MVVM (Model-View-ViewModel)

Each feature follows MVVM structure:

```swift
// View
struct PlayerView: View {
    @StateObject var viewModel: PlayerViewModel

    var body: some View {
        // UI implementation
    }
}

// ViewModel
class PlayerViewModel: ObservableObject {
    @Published var isPlaying: Bool
    @Published var currentPosition: TimeInterval
    @Published var playbackSpeed: Float

    private let audioService: AudioService
    private let bookService: BookService

    func play() { /* ... */ }
    func pause() { /* ... */ }
    func seek(to position: TimeInterval) { /* ... */ }
}

// Model
struct Book {
    let id: UUID
    let title: String
    let author: String
    // ...
}
```

### Service Layer

Services handle business logic and external dependencies:

```swift
protocol TTSService {
    func generateAudio(for text: String, voice: Voice) async throws -> AudioData
}

protocol EmbeddingService {
    func generateEmbeddings(for paragraphs: [String]) async throws -> [[Float]]
    func search(query: String, in embeddings: [[Float]]) -> [SearchResult]
}

protocol SyncService {
    func syncProgress(for book: Book, position: PlaybackPosition) async throws
    func fetchLatestProgress(for book: Book) async throws -> PlaybackPosition?
}
```

## Core Data Model

### Entities

**Book**
```swift
Book {
  id: UUID
  title: String
  author: String
  coverImage: Data?
  importedAt: Date
  lastOpenedAt: Date

  chapters: [Chapter]
  totalWordCount: Int
  estimatedDuration: Duration  // Based on avg TTS speed
}
```

**Chapter**
```swift
Chapter {
  id: UUID
  bookId: UUID
  index: Int
  title: String

  paragraphs: [Paragraph]
  wordCount: Int
  startWord: Int  // Global word index in book
}
```

**Paragraph**
```swift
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

**PlaybackState**
```swift
PlaybackState {
  bookId: UUID
  chapterIndex: Int
  paragraphIndex: Int
  audioOffset: TimeInterval  // Within current paragraph

  playbackSpeed: Float  // 0.5x - 3.0x
  voiceId: String
  updatedAt: Date
}
```

## Sync Strategy

### Local-First Architecture

1. **Immediate Persistence**: Core Data writes on every state change
2. **Background Sync**: CloudKit synchronization in background
3. **Conflict Resolution**: Most recent timestamp wins
4. **Offline Support**: Full functionality without network

### Position Tracking

Position updates trigger on:
- Pause
- Seek/skip
- Chapter navigation
- App background
- Every 30 seconds during playback

## Audio Playback Architecture

```
┌─────────────┐     ┌──────────────┐     ┌─────────────┐
│   Player    │────▶│ Audio Queue  │────▶│ TTS Service │
│  Controls   │     │  (Buffer)    │     │  (OpenAI)   │
└─────────────┘     └──────────────┘     └─────────────┘
       │                   │                    │
       │              ┌────▼────┐               │
       │              │  Cache  │◀──────────────┘
       │              │ (Local) │
       │              └─────────┘
       │                   │
       └───────────────────┘
```

### Audio Queue Manager

Responsibilities:
- Pre-buffer 3-5 paragraphs ahead
- Manage playback queue
- Handle speed changes
- Seamless paragraph transitions

### Audio Caching

- **Cache key**: `{paragraphId}_{voiceId}_{speed}`
- **Storage**: File system + Core Data index
- **Cleanup**: LRU (Least Recently Used)
- **Max size**: 500MB (configurable)

## Embedding & Search

### Vector Storage

```swift
ParagraphEmbedding {
  paragraphId: UUID
  embedding: [Float]  // 1536 dimensions for text-embedding-3-small
  generatedAt: Date
}
```

### Search Implementation

```swift
import Accelerate

func cosineSimilarity(query: [Float], embeddings: [[Float]]) -> [Float] {
    // Use vDSP_dotpr for SIMD-accelerated dot product
    // Memory-map embedding files for fast access
    // Target: <200ms for 2,000 paragraphs
}
```

### Embedding Generation

- Triggered on EPUB import
- Background processing to avoid blocking UI
- Stored locally in binary format
- Pre-normalized for fast similarity search

## Lock Screen Integration

Using `MPNowPlayingInfoCenter`:

```swift
class NowPlayingManager {
    func updateNowPlaying(book: Book, chapter: Chapter, position: TimeInterval) {
        var nowPlayingInfo = [String: Any]()
        nowPlayingInfo[MPMediaItemPropertyTitle] = book.title
        nowPlayingInfo[MPMediaItemPropertyArtist] = book.author
        nowPlayingInfo[MPMediaItemPropertyArtwork] = MPMediaItemArtwork(image: coverImage)
        nowPlayingInfo[MPNowPlayingInfoPropertyElapsedPlaybackTime] = position
        // ...
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nowPlayingInfo
    }
}
```

## Security

### API Key Storage

```swift
import KeychainAccess

class SecureStorage {
    private let keychain = Keychain(service: "com.multiverse.bookclub")
        .accessibility(.whenUnlocked)

    func storeAPIKey(_ key: String, for provider: APIProvider) throws {
        try keychain.set(key, key: provider.rawValue)
    }

    func retrieveAPIKey(for provider: APIProvider) throws -> String? {
        try keychain.get(provider.rawValue)
    }
}
```

### Data Protection

- API keys: iOS Keychain with `kSecAttrAccessibleWhenUnlocked`
- User data: Core Data with encryption at rest
- Network: TLS 1.3 minimum
- No sensitive data in logs

## Performance Targets

| Metric | Target | Measurement |
|--------|--------|-------------|
| App launch to Home | < 1.5s | P95 on iPhone 12+ |
| First audio (cold) | < 5s | P95 from tap to sound |
| Resume (cached) | < 1s | P95 from tap to sound |
| Vector search | < 200ms | For books up to 200K words |
| EPUB import | < 10s | P95 for 80K word book |
| Memory (active) | < 200MB | Peak during playback |
| Memory (background) | < 50MB | Background audio |
| Battery (background) | < 5%/hour | iPhone 13, audio only |

## Background Modes

Required capabilities:
- **Audio**: Background audio playback
- **Background fetch**: Sync position updates
- **Remote notifications**: Sync triggers (optional)

## Accessibility

All views implement:
- VoiceOver labels and hints
- Dynamic Type support
- Reduce Motion respect
- Voice Control compatibility
- High contrast support

## Related Documentation

- [API Integrations](./api-integrations.md) - External API details
- [Backend Architecture](./backend-architecture.md) - Server-side structure
- [Screen Specifications](../design/screens.md) - UI implementation
