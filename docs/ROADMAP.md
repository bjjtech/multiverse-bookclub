# Multiverse Book Club - Roadmap

> "The journey of a thousand audiobooks begins with a single play button."

This roadmap organizes work into **sequential groups** with explicit dependencies.

---

## How to Read This Roadmap

```
GROUP A (Foundation)     ← Must complete first
    ├── Task 1          ← Can run in parallel within group
    ├── Task 2          ← Some tasks have dependencies
    └── Task 3          ← Check task notes for blockers
         ↓
GROUP B (Core Features)  ← Starts after A completes
    ├── Task 4
    ├── Task 5
    └── Task 6
         ↓
       ...and so on
```

**Priority Key:**
- 🎯 = Critical path (blocks other work)
- ✨ = Delightful (adds joy)
- 💰 = Revenue enabler
- 🔒 = Security sensitive

---

## Release Strategy

| Release | Groups | What Ships |
|---------|--------|------------|
| **MVP** | A-E + X | Core app + 25 curated books + Ask feature |
| **V1.0** | + F-H | Accounts, sync, subscription |
| **V1.1** | + I-M | Sleep timer, skins, recaps, bookmarks |
| **V1.2** | + N-P | CarPlay, Terminal skin, enhanced narration |
| **V2.0** | + Q-U + R | Polish, Terminal Edition (separate app), advanced features |

**Important:** Terminal Edition (GROUP R) is deferred to V2.0 as a separate product.

---

## GROUP A: Foundation
*The bones. Nothing works without these.*

### A1: iOS Project Scaffold 🎯 ✅
Set up the Xcode project with proper structure.

```
MultiverseBookClub/
├── App/
├── Features/
├── Services/
├── Models/
├── Persistence/
└── Utilities/
```

- ✅ Create Xcode project (iOS 17+, Swift, SwiftUI)
- ✅ Set up folder structure per OPENSPEC
- ✅ Configure build settings, schemes
- ✅ Add .gitignore, README

### A2: Core Data Models 🎯 ✅
The data layer everything else builds on.

- ✅ Book, Chapter, Paragraph entities
- ✅ AudioSegment entity
- ✅ PlaybackState entity
- ✅ Set up Core Data stack
- ✅ Add migrations support

**Status**: COMPLETE (2026-01-09)
**Files**: `MultiverseBookClub/MultiverseBookClub.xcdatamodeld/`, `MultiverseBookClub/Persistence/CoreDataStack.swift`, `MultiverseBookClub/Models/*Entity+CoreData*.swift`

### A3: Design System Foundation ✨ ✅
Colors, typography, components.

- ✅ Implement color palette from spec (Midnight theme)
- ✅ Typography scale (SF Pro hierarchy)
- ✅ Basic components: buttons, cards, progress bars
- ✅ "Teal dot" brand element

**Status**: COMPLETE (2026-01-09)
**Files**: `MultiverseBookClub/DesignSystem/` - Colors, Typography, Buttons, Cards, ProgressViews + README

### A4: EPUB Parser 🎯 ✅
Turn EPUBs into structured data.

- ✅ Import EPUBKit or implement parsing (ZIPFoundation + custom XML parsers)
- ✅ Extract metadata (title, author, cover)
- ✅ Parse chapter structure (NCX/NAV)
- ✅ Split into paragraphs with word counts
- ✅ Handle edge cases (malformed EPUBs)

**Status**: COMPLETE (2026-01-09)
**Files**: `MultiverseBookClub/Utilities/EPUBKit/EPUBParser.swift`, `MultiverseBookClub/Utilities/EPUBKit/XMLParsers.swift`, `MultiverseBookClub/Models/EPUBMetadata.swift`, `MultiverseBookClub/Features/Import/EPUBImporter.swift`, `MultiverseBookClub/Features/Import/ImportProgressView.swift`
**Tests**: `MultiverseBookClubTests/EPUBParserTests.swift` (15 tests, all passing)

---

## GROUP B: Playback Core
*Make sound come out. The core magic.*

**Note:** B2 depends on B1. B4 depends on B2.

### B1: OpenAI TTS Service 🎯 ✅
The voice that reads your books.

- ✅ TTS API integration (`tts-1` endpoint)
- ✅ Voice selection (6 voices: alloy, echo, fable, onyx, nova, shimmer)
- ✅ Speed control (0.25x - 4.0x with presets)
- ✅ Error handling, retry logic (3 attempts with exponential backoff)
- ✅ Batch generation support
- ✅ Cost & duration estimation
- ✅ Secure API key storage (Keychain)

**Status**: COMPLETE (2026-01-09)
**Files**: `MultiverseBookClub/Services/TTSService.swift`, `MultiverseBookClub/Models/TTSModels.swift`, `MultiverseBookClub/Utilities/KeychainManager.swift`
**Tests**: `MultiverseBookClubTests/TTSServiceTests.swift` (31 tests, all passing)

### B2: Audio Queue Manager 🎯 ✅
Seamless paragraph-to-paragraph playback.

- ✅ AVFoundation audio player wrapper with AVAudioPlayer
- ✅ Queue management (current item + configurable buffer)
- ✅ Pre-fetch 3 paragraphs ahead (configurable)
- ✅ Automatic advancement to next paragraph
- ✅ Background audio support with interruption handling
- ✅ Playback controls (play, pause, stop, skip, seek)
- ✅ Progress tracking with 0.1s updates
- ✅ Speed control integration
- ✅ Integration with TTS service and cache

**Status**: COMPLETE (2026-01-09)
**Files**: `MultiverseBookClub/Services/AudioQueueManager.swift`, `MultiverseBookClub/Models/AudioPlayerModels.swift`
**Tests**: `MultiverseBookClubTests/AudioQueueManagerTests.swift` (21 tests, all passing)

### B3: Local Audio Cache 💰 ✅
Never pay twice for the same paragraph.

- ✅ File system storage for MP3s
- ✅ Cache key: `{paragraphId}_{voiceId}_{speed}`
- ✅ LRU cleanup when over 500MB
- ✅ Cache survival across app updates

**Status**: COMPLETE (2026-01-09)
**Files**: `ios/MultiverseBookClub/Services/AudioCacheManager.swift`, `ios/MultiverseBookClubTests/AudioCacheManagerTests.swift`

### B4: Position Tracking 🎯 ✅
Never lose your place. Ever.

- ✅ Word-level position tracking
- ✅ Persist on pause, seek, background
- ✅ Core Data persistence
- ✅ Timestamp within audio segment
- ✅ Resume exactly where you left off

**Status**: COMPLETE (2026-01-09)
**Files**: `ios/MultiverseBookClub/Services/PositionTracker.swift`, `ios/MultiverseBookClubTests/PositionTrackerTests.swift`
**Tests**: 28 tests, all passing

---

## GROUP C: Essential UI
*What users see and touch.*

### C1: Home Screen ✨
The welcoming front door.

- "Home." header with teal dot
- Horizontal scroll book carousels
- Section labels (uppercase, spaced)
- Book cover grid layout
- Pull to refresh (future)

### C2: My Books Screen
Your personal library.

- "My Books." header
- Teal "+" add button
- 2-column grid of books
- Progress indicators on covers
- Empty state with friendly message

### C3: Player Screen ✨
Where the magic happens.

- Large cover art (gradient background)
- Chapter title display
- Progress percentage
- Scrubber with time labels
- Playback controls row
- Beautiful transitions

### C4: Playback Controls ✨
The buttons that control everything.

- Play/Pause (big, centered, lavender)
- Skip back 15s / forward 30s
- Speed control button
- Chapter list button
- Sleep timer button
- Ask button (teal, prominent!)

### C5: Mini Player Bar ✨
Persistent, always accessible.

- Cover thumbnail
- Title + time remaining
- Play button
- Skip 30s button
- Ask button (mic icon)
- Smooth expand/collapse animation

### C6: Tab Bar Navigation
Move between screens.

- Home, My Books, Discover, Profile tabs
- Active/inactive states
- Mini player sits above it

---

## GROUP D: Import & Library
*Getting books into the app.*

### D1: File Import Flow
Bring in user EPUBs.

- Document picker (Files, iCloud, Dropbox)
- Import progress indicator
- Extract metadata immediately
- Show book in library fast
- Background processing for rest

### D2: Curated Books Bundle ✨
25 classics, ready to go.

- Bundle EPUBs in app (~50MB)
- High-quality cover art
- Pre-organized into collections
- "START HERE" featured section
- Zero friction first experience

### D3: Pre-generated Embeddings
Ask feature ready from day one for curated books.

- Generate embeddings for 25 books
- Bundle in app (~15MB)
- Instant Ask for curated library
- No API key needed for these

### D4: Library Management
Organize your books.

- Sort: recent, title, author, date added
- Search by title/author
- Delete books
- Book detail view

---

## GROUP E: Ask the Book (Core)
*The killer feature. Grounded AI.*

### E1: Embedding Service 🎯
Index books for semantic search.

- OpenAI embeddings API integration
- Generate per-paragraph embeddings
- Store locally (binary format)
- Background generation on import

### E2: Vector Search
Find relevant passages.

- Cosine similarity search
- Top-k retrieval
- Position-aware filtering (spoilers)
- Fast local search (Accelerate framework)

### E3: Claude Integration 🎯
The brain that answers questions.

- Anthropic API integration
- Grounded prompt template
- Citation formatting
- Spoiler mode handling
- Error handling

### E4: Ask Sheet UI ✨
Beautiful Q&A interface.

- Bottom sheet modal
- Scope tabs (Recent/Chapter/Listened)
- Input field with send button
- Response cards with citations
- "Resume playback" button

### E5: Citation Jump
Tap to hear the source.

- Tappable chapter/timestamp citations
- Jump to exact position
- Smooth transition
- "Return to where you were" option

---

## GROUP X: Testing & QA
*Quality assurance runs parallel with development.*

**Note:** This group runs continuously alongside development, not sequentially.

### X1: Unit Test Framework 🎯
Testable foundation.

- XCTest project setup
- Test targets for each module
- Mock services for TTS/Claude APIs
- Target: 70% code coverage for core services

### X2: Integration Tests
End-to-end feature tests.

- EPUB parsing test suite (10+ sample files)
- Audio playback flow tests
- Position sync/conflict tests
- Ask feature grounding verification

### X3: UI Tests
User flow testing.

- Import → Play flow
- Ask → Citation jump flow
- Settings changes
- Offline mode behavior

### X4: Performance Testing
Ensure targets are met.

- Launch time benchmarks
- TTS first-audio latency
- Vector search timing
- Memory usage profiling
- Run on iPhone 12 (baseline device)

### X5: TestFlight Beta
Real user feedback.

- Private beta: 50 invited testers
- Feedback collection (in-app form)
- Crash reporting (Sentry or similar)
- 2-3 week beta period before launch

### X6: App Store Preparation
Ready for review.

- Screenshots (10)
- App preview video (30s)
- Privacy policy URL
- Test account for reviewers
- Demo mode explanation

---

## GROUP F: Account System
*Sync across devices, unlock Pro.*

### F1: Auth Service 🔒
Sign in, sign up, stay signed in.

- Sign in with Apple
- Email + password
- Secure token storage (Keychain)
- Session management

### F2: Supabase Backend Setup 🎯🔒
The cloud infrastructure.

- Supabase project setup
- Database schema (users, books, progress)
- Row-level security policies
- API keys management

### F3: Sync Service
Keep everything in sync.

- Position sync (real-time)
- Library sync (periodic)
- Conflict resolution
- Offline queue

### F4: API Key Management 🔒
Secure storage for user keys.

- Encrypted storage
- Key validation
- Key rotation support
- Usage tracking

### F5: Profile Screen
Account settings home.

- Profile display/edit
- Subscription status
- API keys management
- Sign out

---

## GROUP G: Onboarding & First Run
*First impressions matter. Make them delightful.*

### G1: Welcome Flow ✨
7 screens of joy.

- "📚 → 🎧 → 🤯" animation
- "Ever zone out?" hook screen
- Sign up screen (fun copy)
- Tier selection
- Starter kit reveal
- Secret teaser (hidden themes)
- "Ready?" finale

### G2: Micro-interactions ✨
The little things that delight.

- Haptics on every tap
- Paper rustle sounds on swipe
- Book spine progress dots
- "Impatient?" easter egg
- Satisfying "thunk" sounds

### G3: API Key Setup Flow 🔒
Painless key entry.

- Deep links to OpenAI/Anthropic
- Clear instructions
- Key validation feedback
- "Skip for now" option

---

## GROUP H: Subscription & Monetization
*The business model.*

### H1: StoreKit Integration 💰
In-app purchases.

- Pro subscription ($9.99/mo)
- Free trial (7 days)
- Restore purchases
- Receipt validation

### H2: Tier Gating 💰
Free vs Standard vs Pro features.

- Feature flags per tier
- Upgrade prompts (non-annoying)
- Usage limits (Free: 5 asks/day)
- Pro badge/indicator

### H3: Usage Tracking 💰
Know your costs.

- TTS characters generated
- Claude API calls
- Monthly spend estimate
- Budget limits (optional)

---

## GROUP I: Enhanced Playback
*Making the audio experience better.*

### I1: Sleep Timer ✨
Fall asleep listening.

- Preset times (15m, 30m, 45m, 1h)
- "End of chapter" option
- Volume fade in final 30s
- Resume reminder

### I2: Basic Text Preprocessing
Better TTS without extra API cost.

- Ellipsis for pauses
- Spell out numbers
- Scene break detection
- Chapter heading pauses

### I3: Chapter Navigation
Jump around easily.

- Chapter list overlay
- Chapter markers on scrubber
- Jump to chapter
- Position saved before jump

### I4: Lock Screen Controls
Control from anywhere.

- Now Playing info
- Play/pause/skip
- Cover art
- MPNowPlayingInfoCenter

---

## GROUP J: Skins & Unlockables
*Variety is the spice of life.*

### J1: Theme Engine ✨
Dynamic theming system.

- Skin data model
- Color variables
- Theme switching
- Persist preference

### J2: Unlock System ✨
Earn your themes.

- Track unlock conditions
- Milestone detection
- Unlock notification
- Preview unlocked skin

### J3: First Skins ✨
Initial theme collection.

- Midnight (default)
- Asteroids (neon green)
- Parchment (sepia)
- Noir (black/white/red)

### J4: Unlock Celebration ✨
Make unlocks feel special.

- Confetti animation
- Haptic feedback
- Auto-preview new skin
- "Keep it" / "Maybe later"

---

## GROUP K: Predictive Ask
*Anticipate user questions.*

### K1: Quick Prompts (Static)
Common questions always available.

- "What happened?"
- "Who is this?"
- "Summarize recent"
- Horizontal scroll chips

### K2: Context-Aware Prompts
Smart questions based on content.

- Analyze recent paragraphs
- Generate probable questions
- Cache during pauses
- Display on Ask open

### K3: Crowdsourced Questions
What did others ask here?

- Backend: popular_questions table
- Anonymized question tracking
- "(142 asked)" badges
- Cluster similar questions

---

## GROUP L: "Previously On..." Recaps
*Never forget what happened.*

### L1: Chapter Summary Generation
AI-generated recaps.

- Trigger on chapter complete
- Claude summarization
- Key moments extraction
- Character mentions

### L2: Welcome Back Screen ✨
Recap after long breaks.

- Detect 24h+ absence
- Show condensed recap
- Character reminders
- "Resume" / "Full recap"

### L3: Audio Recaps (Pro) 💰
Listen to your recap.

- TTS for recap text
- "Read me in" button
- Interrupt to skip
- Perfect for CarPlay

---

## GROUP M: Audio Bookmarks
*Mark moments that matter.*

### M1: Bookmark Creation ✨
Drop a pin.

- Long-press play to bookmark
- Haptic confirmation
- Toast notification
- Auto-save position

### M2: Bookmark Display
See your marks.

- Dots on scrubber
- Bookmark list view
- Timestamp + surrounding text
- Jump to bookmark

### M3: Bookmark Notes
Add context.

- Optional note on bookmark
- Edit/delete bookmarks
- Search bookmarks

---

## GROUP N: CarPlay Integration
*The zoned-out driver's savior.*

### N1: CarPlay App Setup 🎯
Register for CarPlay.

- CarPlay entitlement
- CPTemplate setup
- Audio session configuration

### N2: CarPlay Player UI ✨
Big buttons, glanceable.

- Large cover art
- Chapter title
- Play/Skip buttons (huge)
- BIG ASK BUTTON

### N3: Voice Ask (CarPlay) ✨
Hands-free questions.

- Tap Ask → listen
- Speech recognition
- TTS response
- Auto-resume

### N4: Voice Commands
Quick voice shortcuts.

- "What's happening?"
- "Who's talking?"
- "Recap"
- "Go back"

---

## GROUP O: Terminal Skin (iOS)
*For the nerds who find it.*

### O1: Terminal Theme ✨
Full UI transformation.

- Monospace everything
- Command-line aesthetic
- ASCII progress bars
- Green on black

### O2: Terminal Commands ✨
Easter egg: type real commands.

- `ls` - list books
- `pwd` - current position
- `grep` - search book
- `sudo rm -rf /` - "Nice try"

### O3: External Keyboard Support
Full keyboard navigation.

- Vim-style hjkl
- Tab navigation
- Type to search
- `?` quick ask

---

## GROUP P: Enhanced Narration (Pro)
*Sound like a real audiobook.*

### P1: Claude Analysis Pipeline 💰
Intelligent text analysis.

- Per-paragraph analysis
- Dialogue detection
- Emotion tagging
- Pace suggestions

### P2: Performance Preprocessing 💰
Apply analysis to TTS.

- Dynamic pauses
- Emotional cues
- Scene transitions
- Store with paragraph

### P3: Multi-Voice Dialogue 💰
Different voices for characters.

- Character detection
- Voice assignment
- Switch mid-paragraph
- User customization

---

## GROUP Q: Polish & Delight
*The details that make it special.*

### Q1: Gestures ✨
Natural interactions.

- Swipe down to minimize player
- Double-tap cover for play/pause
- Two-finger speed adjust
- Shake to bookmark

### Q2: Haptics ✨
Feel the app.

- Chapter change tap
- Bookmark success
- Ask thinking pulse
- Unlock celebration

### Q3: Animations ✨
Smooth and satisfying.

- Mini player ↔ full player morph
- Ask response "type in"
- Progress ring fill
- Cover art pulse with audio

### Q4: Sounds ✨
Audio feedback.

- Paper rustle on swipe
- Soft "thunk" for book select
- Gentle chime for unlock
- Optional: toggle in settings

---

## GROUP R: Terminal Edition (Separate App)
*For developers who live in the terminal.*

**⚠️ DEFERRED TO V2.0:** This is a separate product requiring its own codebase (Rust). Ship iOS app first, validate market, then build Terminal Edition.

### R1: Rust CLI Foundation
The bones of the CLI.

- Project setup (Cargo)
- Command structure (clap)
- Config file support
- Library path management

### R2: TUI Mode ✨
Interactive terminal interface.

- ratatui UI
- Player display
- Progress bar
- Keyboard shortcuts

### R3: Audio Playback (CLI)
Sound from terminal.

- rodio/cpal integration
- Background playback
- Daemon mode
- Cross-platform

### R4: Ask Integration (CLI)
Questions from command line.

- `multiverse ask "..."`
- Pipe support
- JSON output option
- Citation display

### R5: Sync with iOS
Same books, same position.

- Auth flow (browser OAuth)
- Sync service client
- Position sync
- Library sync

### R6: Editor Integrations
Neovim, VS Code, tmux.

- Neovim plugin
- VS Code extension
- tmux status bar
- Scriptable output

---

## GROUP S: Shared Audio Cache (Backend)
*Save money through sharing.*

**⚠️ LEGAL REVIEW REQUIRED:** Sharing TTS audio of copyrighted books may have copyright implications. V1 should only share audio for public domain curated books. Consult IP attorney before expanding to user-uploaded content.

### S1: CDN Setup
Host shared audio.

- Cloudflare R2 or S3
- Content hashing
- Metadata storage

### S2: Hash Lookup Service
Check before generating.

- Hash index database
- Lookup API
- Fast response

### S3: Upload Pipeline
Contribute to the cache.

- Upload after generation
- Verify integrity
- Update index

### S4: Pre-generate Curated Books 💰
Free tier audio ready.

- Generate all 25 books
- All voices/speeds
- Host on CDN
- Zero cost playback

---

## GROUP T: Additional Skins
*More themes to unlock.*

### T1: Nature Skins ✨
- Ocean (deep blues)
- Forest (dark greens)
- Sunrise (warm oranges)

### T2: Genre Skins ✨
- Cosmos (sci-fi)
- Gothic (horror)
- Stoic (philosophy)

### T3: Special Skins ✨
- Kindle (e-ink)
- Minimalist (pure white)
- Vintage (art deco)

### T4: Seasonal Skins ✨
- Spooky (October)
- Cozy (winter)
- Fresh (spring)

### T5: Pro Exclusive Skins 💰
- Luxury (gold foil)
- Aurora (animated)

---

## GROUP U: Advanced Features
*Future enhancements.*

### U1: Word-Level Highlighting
Karaoke-style follow along.

### U2: Quick Voice Notes
Tap-hold to record memo.

### U3: Share Quote Cards
Beautiful shareable quotes.

### U4: "Remind Me" Feature
Notify when character reappears.

### U5: Companion Read Mode
Split screen: text + audio.

### U6: Offline Mode
Pre-generate entire book.

### U7: Import from URL
Project Gutenberg links.

### U8: Apple Watch App
Wrist controls.

### U9: Ambient Soundscapes
Background: rain, coffee shop.

---

## Dependency Graph

```
                    ┌─────────┐
                    │ GROUP A │ Foundation
                    └────┬────┘
                         │
          ┌──────────────┼──────────────┐
          ▼              ▼              ▼
     ┌─────────┐   ┌─────────┐   ┌─────────┐
     │ GROUP B │   │ GROUP C │   │ GROUP D │
     │Playback │   │   UI    │   │ Import  │
     └────┬────┘   └────┬────┘   └────┬────┘
          │              │              │
          └──────────────┼──────────────┘
                         ▼
                    ┌─────────┐
                    │ GROUP E │ Ask the Book
                    └────┬────┘
                         │
          ┌──────────────┼──────────────┐
          ▼              ▼              ▼
     ┌─────────┐   ┌─────────┐   ┌─────────┐
     │ GROUP F │   │ GROUP G │   │ GROUP H │
     │ Account │   │Onboard  │   │  Subs   │
     └────┬────┘   └────┬────┘   └────┬────┘
          │              │              │
          └──────────────┼──────────────┘
                         ▼
     ┌───────────────────┼───────────────────┐
     ▼         ▼         ▼         ▼         ▼
┌───────┐ ┌───────┐ ┌───────┐ ┌───────┐ ┌───────┐
│GROUP I│ │GROUP J│ │GROUP K│ │GROUP L│ │GROUP M│
│PlayEnh│ │ Skins │ │PredAsk│ │Recaps │ │Bookm. │
└───────┘ └───────┘ └───────┘ └───────┘ └───────┘
                         │
          ┌──────────────┼──────────────┐
          ▼              ▼              ▼
     ┌─────────┐   ┌─────────┐   ┌─────────┐
     │ GROUP N │   │ GROUP O │   │ GROUP P │
     │ CarPlay │   │Terminal │   │Pro Narr │
     │         │   │  Skin   │   │         │
     └─────────┘   └─────────┘   └─────────┘
                         │
          ┌──────────────┼──────────────┐
          ▼              ▼              ▼
     ┌─────────┐   ┌─────────┐   ┌─────────┐
     │ GROUP Q │   │ GROUP R │   │ GROUP S │
     │ Polish  │   │Terminal │   │ Shared  │
     │         │   │ Edition │   │ Cache   │
     └─────────┘   └─────────┘   └─────────┘
                         │
                         ▼
                    ┌─────────┐
                    │GROUP T-U│ More Skins, Advanced
                    └─────────┘
```

---

## Quick Reference: What Ships When

### MVP (Groups A-E + X)
- Import EPUB ✓
- Play with TTS ✓
- Position tracking ✓
- 25 curated books ✓
- Ask the Book ✓
- Basic UI ✓
- Unit & integration tests ✓
- TestFlight beta ✓

### V1.0 (Add F-H)
- Accounts & sync ✓
- Onboarding ✓
- Pro subscription ✓

### V1.1 (Add I-M)
- Sleep timer ✓
- Skins & unlocks ✓
- Predictive Ask ✓
- Recaps ✓
- Bookmarks ✓

### V1.2 (Add N-P)
- CarPlay ✓
- Terminal skin (iOS) ✓
- Enhanced narration ✓

### V2.0 (Add Q-U + R)
- Polish & delight ✓
- Shared audio cache ✓
- Advanced features ✓
- **Terminal Edition (separate CLI app)** ✓

---

## Fun & Whimsy Checklist

Make sure these delightful touches ship:

- [ ] Teal dot after "Home." and "My Books."
- [ ] Paper rustle sound on swipe
- [ ] "Impatient? We like it." easter egg
- [ ] Progress dots shaped like book spines
- [ ] Confetti on skin unlock
- [ ] `sudo rm -rf /` → "Nice try. Position saved."
- [ ] Konami code reveals Terminal Edition
- [ ] "Classics that don't suck." copy
- [ ] Satisfying "thunk" when selecting book
- [ ] Chapter change haptic
- [ ] "(142 people asked)" social proof
- [ ] "It's been a while..." welcome back
- [ ] "You found it." terminal discovery
- [ ] 7-tap version easter egg
- [ ] Import README.epub joke
- [ ] "Ah, a person of culture." AI response

---

*Remember: Ship fast, iterate faster. But never ship something that loses someone's place in their book. That's unforgivable.*
