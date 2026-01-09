# Repository Structure

**Updated**: 2026-01-09

## Overview

This is a monorepo containing multiple components of the Multiverse Book Club platform.

## Directory Structure

```
multiverse_bookclub/
├── ios/                           # iOS app (Swift, SwiftUI)
│   ├── MultiverseBookClub/       # Main app source
│   │   ├── App/                  # App entry point
│   │   ├── Features/             # Feature modules (Library, Player, AskBook, Import, Settings)
│   │   ├── Services/             # Business logic (TTS, Claude, Embeddings)
│   │   ├── Models/               # Data models
│   │   ├── Persistence/          # Core Data stack
│   │   └── Utilities/            # Helpers and extensions
│   ├── MultiverseBookClubTests/  # Unit and integration tests
│   ├── MultiverseBookClub.xcodeproj/
│   ├── project.yml               # XcodeGen configuration
│   └── README.md                 # iOS-specific docs
│
├── backend/                       # Backend services (V1.0+)
│   ├── supabase/                 # Supabase configuration (GROUP F)
│   │   ├── functions/            # Edge functions
│   │   └── migrations/           # Database schema
│   ├── shared-cache/             # Shared audio cache service (GROUP S)
│   └── api/                      # API gateway utilities
│
├── terminal/                      # Terminal Edition (V2.0+, GROUP R)
│   ├── src/                      # Rust source code
│   ├── Cargo.toml                # Rust dependencies
│   └── README.md                 # Terminal edition docs
│
├── docs/                          # Documentation
│   ├── OPENSPEC.md               # Complete technical specification
│   ├── ROADMAP.md                # Implementation plan & progress
│   ├── REPOSITORY-STRUCTURE.md   # This file
│   └── *-COMPLETION-SUMMARY.md   # Feature completion summaries
│
├── .gitignore                     # Git ignore rules
├── .claude/                       # Claude Code configuration
├── Claude.md                      # Claude integration instructions
└── README.md                      # Main project readme
```

## Component Status

### iOS App (`ios/`)
**Status**: In Development (MVP Phase)
**Completed Groups**: A (Foundation)
**Next**: GROUP B (Playback Core)

### Backend (`backend/`)
**Status**: Placeholder
**Starts**: GROUP F (V1.0)
**Components**:
- Supabase for auth, database, sync
- Cloudflare R2 for shared audio cache
- Node.js/TypeScript API gateway

### Terminal Edition (`terminal/`)
**Status**: Not Started
**Starts**: GROUP R (V2.0)
**Tech**: Rust CLI with TUI (ratatui)

## Development Workflow

### iOS Development

```bash
cd ios
xcodegen generate          # Generate Xcode project
open MultiverseBookClub.xcodeproj
# Cmd+R to run
```

### Backend Development (Future)

```bash
cd backend
npm install
supabase start             # Local Supabase
npm run dev                # API gateway
```

### Terminal Edition (Future)

```bash
cd terminal
cargo build                # Build Rust CLI
cargo run                  # Run locally
```

## Why This Structure?

This monorepo structure provides:

1. **Clear Separation**: Each platform/service has its own directory
2. **Shared Documentation**: Centralized docs in `docs/`
3. **Independent Deployment**: Each component can be deployed separately
4. **Future Scalability**: Easy to add new platforms (Android, Web, etc.)
5. **Version Control**: Single repo = single source of truth

## Migration from Flat Structure

**Date**: 2026-01-09

Previously, iOS files were at the root level. We reorganized to:
- Move iOS code → `ios/`
- Move documentation → `docs/`
- Create placeholder → `backend/`

All git history preserved. Xcode project regenerated successfully.

## Adding New Components

When adding new components (e.g., web app, Android):

```bash
mkdir web
# or
mkdir android
```

Follow the same pattern: each component gets its own README and clear boundaries.

## Documentation Organization

- **High-level**: `README.md` (root)
- **Specifications**: `docs/OPENSPEC.md`
- **Progress**: `docs/ROADMAP.md`
- **Component-specific**: `<component>/README.md`
- **Features**: `docs/*-COMPLETION-SUMMARY.md`

## Questions?

See `README.md` for getting started, or `docs/OPENSPEC.md` for technical details.
