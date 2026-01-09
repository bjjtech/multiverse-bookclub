# Multiverse Book Club

Transform any EPUB into a high-quality audiobook with natural TTS and an AI companion that actually remembers what happened.

## What It Does

- **Fast to first audio**: Hear your book within seconds of uploading
- **Never lose your place**: Word-level position tracking that persists everywhere
- **Grounded AI**: Ask questions about the book, get answers with citations
- **Spoiler-aware**: The AI respects your reading position

## Features

- EPUB import with instant playback
- OpenAI TTS with streaming generation
- Word-precise position sync across devices
- "Ask the Book" feature powered by Claude
- 25 curated classics included
- CarPlay integration
- Multiple themes (unlock by listening)

## Platform

iOS app with sync across devices. Terminal edition for developers (hidden easter egg).

## Repository Structure

```
multiverse_bookclub/
├── ios/                    # iOS app (Swift, SwiftUI)
│   ├── MultiverseBookClub/
│   ├── MultiverseBookClubTests/
│   └── README.md
├── backend/                # Backend services (coming in V1.0+)
│   └── (Supabase functions, shared cache, sync)
├── docs/                   # Documentation
│   ├── ROADMAP.md
│   ├── OPENSPEC.md
│   └── completion summaries
└── README.md              # This file
```

## Tech Stack

**iOS App:**
- SwiftUI + Core Data
- OpenAI TTS API
- Claude API (Sonnet)
- OpenAI Embeddings
- AVFoundation for playback

**Backend (V1.0+):**
- Supabase (auth, database, sync)
- Cloudflare R2 (shared audio cache)
- Node.js/TypeScript (API gateway)

## Getting Started

- **Documentation**: See `docs/OPENSPEC.md` for complete specification and `docs/ROADMAP.md` for implementation plan
- **iOS Development**: See `ios/README.md` for iOS-specific setup instructions
