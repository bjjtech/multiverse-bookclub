# Multiverse Book Club - iOS App

The iOS client for Multiverse Book Club.

## Requirements

- Xcode 15.0+ (macOS)
- iOS 17.0+ deployment target
- Swift 5.9+
- CocoaPods or Swift Package Manager

## Setup

### 1. Install Dependencies

The project uses [XcodeGen](https://github.com/yonaskolb/XcodeGen) for project generation:

```bash
# Install xcodegen
brew install xcodegen

# Generate Xcode project
xcodegen generate
```

### 2. Open Project

```bash
open MultiverseBookClub.xcodeproj
```

### 3. Build & Run

Select a simulator or device and hit `Cmd+R`.

## Project Structure

```
MultiverseBookClub/
├── App/                    # App entry point
│   ├── MultiverseBookClubApp.swift
│   └── AppDelegate.swift
├── Features/               # Feature modules
│   ├── Library/           # Book library
│   ├── Player/            # Audio player
│   ├── AskBook/           # AI Q&A feature
│   ├── Import/            # EPUB import
│   └── Settings/          # App settings
├── Services/              # Business logic services
│   ├── TTSService.swift
│   ├── ClaudeService.swift
│   └── EmbeddingService.swift
├── Models/                # Data models
│   ├── Book.swift
│   ├── EPUBMetadata.swift
│   └── ...
├── Persistence/           # Core Data stack
│   └── CoreDataStack.swift
└── Utilities/             # Helpers
    ├── EPUBKit/          # EPUB parsing
    ├── AudioPlayer/      # AVFoundation wrapper
    └── Extensions/       # Swift extensions
```

## Architecture

- **UI**: SwiftUI with MVVM pattern
- **Data**: Core Data for local persistence, CloudKit for sync
- **Concurrency**: Modern async/await throughout
- **Dependencies**: Managed via Swift Package Manager

## Key Features Implemented

✅ **GROUP A - Foundation (COMPLETE)**
- A1: Xcode project scaffold
- A2: Core Data models
- A3: Design system (colors, typography, components)
- A4: EPUB parser with full metadata extraction

🚧 **Coming Next:**
- GROUP B: Playback core (TTS, audio queue, caching)
- GROUP C: Essential UI (home, player, mini player)
- GROUP D: Import & library management
- GROUP E: Ask the Book (AI Q&A with Claude)

## Testing

Run tests with:

```bash
# Command line
xcodebuild test -project MultiverseBookClub.xcodeproj -scheme MultiverseBookClub -destination 'platform=iOS Simulator,name=iPhone 16 Pro'

# Or in Xcode: Cmd+U
```

## Configuration

### API Keys (Required for V1.0)

The app requires API keys for:
- **OpenAI**: TTS generation and embeddings
- **Anthropic**: Claude for "Ask the Book" feature

Keys are stored securely in iOS Keychain and configured in Settings.

### Free Tier

The 25 curated books use pre-generated audio from CDN, so no API keys needed for those!

## Dependencies

- **ZIPFoundation**: EPUB file extraction
- More to be added as features are implemented

## Code Generation

The project uses `xcodegen` to generate the Xcode project from `project.yml`. This makes it easier to:
- Avoid merge conflicts in `.xcodeproj`
- Keep project configuration in version control
- Automate project setup

To regenerate after modifying `project.yml`:

```bash
xcodegen generate
```

## Documentation

See `../docs/` for:
- `OPENSPEC.md`: Complete technical specification
- `ROADMAP.md`: Implementation plan and progress
- Completion summaries for each feature

## Contributing

This is currently a solo project by Jason Fried. Once it's more mature, contribution guidelines will be added.

## License

TBD
