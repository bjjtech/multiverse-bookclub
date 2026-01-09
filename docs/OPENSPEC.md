# Multiverse Book Club - OpenSpec

## Overview

An iOS audiobook app that transforms user-provided EPUBs into high-quality audiobooks with natural TTS, streaming playback, precise position tracking, and an AI-powered "ask the book" feature grounded strictly in book content.

---

## Core Principles

1. **Fast to first audio** - Users should hear their book within seconds of uploading, not minutes.
2. **Never lose your place** - Position tracking is persistent, precise to the word, and survives app restarts.
3. **Grounded AI** - The "ask the book" feature only references actual book content with citations.
4. **Spoiler-aware** - AI respects the user's current reading position unless explicitly allowed to reveal ahead.

---

## Functional Requirements

This section defines formal requirements using RFC 2119 language (MUST, SHOULD, MAY).

### Import & Library

| ID | Requirement | Priority | Acceptance Criteria |
|----|-------------|----------|---------------------|
| FR-001 | The app MUST allow users to import EPUB files from iOS Files, iCloud Drive, and Dropbox | Critical | User can select and import EPUB via document picker |
| FR-002 | The app MUST extract metadata (title, author, cover) within 2 seconds of import | Critical | Metadata visible in library within 2s on iPhone 12+ |
| FR-003 | The app MUST display imported books in the library within 2 seconds | Critical | Book card appears in grid within 2s |
| FR-004 | The app MUST handle malformed EPUBs gracefully with specific error messages | High | Invalid EPUBs show actionable error, no crash |
| FR-005 | The app MUST bundle 25 curated public domain books | Critical | Books available on first launch, no download needed |

### Playback

| ID | Requirement | Priority | Acceptance Criteria |
|----|-------------|----------|---------------------|
| FR-010 | The app MUST generate TTS audio using OpenAI API | Critical | Audio plays for any paragraph |
| FR-011 | The app MUST begin audio playback within 5 seconds of tapping play (cold start) | Critical | P95 latency < 5s on LTE, iPhone 12+ |
| FR-012 | The app MUST resume cached audio within 1 second | Critical | P95 latency < 1s for cached content |
| FR-013 | The app MUST support playback speeds from 0.5x to 3.0x | High | All speeds produce intelligible audio |
| FR-014 | The app MUST support background audio playback | Critical | Audio continues when app backgrounded |
| FR-015 | The app MUST display lock screen controls (play/pause/skip) | Critical | Controls visible via MPNowPlayingInfoCenter |
| FR-016 | The app MUST pre-buffer 3-5 paragraphs ahead of current position | High | No gaps between paragraphs during normal playback |

### Position Tracking

| ID | Requirement | Priority | Acceptance Criteria |
|----|-------------|----------|---------------------|
| FR-020 | The app MUST track position at paragraph + audio offset granularity | Critical | Position accurate to ±1 second |
| FR-021 | The app MUST persist position on pause, seek, skip, or app background | Critical | 100% persistence, zero data loss |
| FR-022 | The app MUST resume at exact saved position after app restart | Critical | Resumes within 1s of saved position |
| FR-023 | The app MUST sync position across devices within 5 seconds | High | Position appears on second device within 5s |

### Ask the Book

| ID | Requirement | Priority | Acceptance Criteria |
|----|-------------|----------|---------------------|
| FR-030 | The app MUST answer questions using ONLY content from the book | Critical | Zero hallucinations in responses |
| FR-031 | The app MUST include chapter citations in responses | Critical | Every factual claim has citation |
| FR-032 | The app MUST respect spoiler mode settings | Critical | No content beyond current position in noSpoilers mode |
| FR-033 | The app MUST allow users to jump to cited passages | High | Tapping citation navigates to that position |
| FR-034 | The app SHOULD generate embeddings for imported books in background | High | Embeddings complete within 5 minutes of import |

### Accounts & Sync

| ID | Requirement | Priority | Acceptance Criteria |
|----|-------------|----------|---------------------|
| FR-040 | The app MUST support Sign in with Apple | Critical | Apple Sign In completes successfully |
| FR-041 | The app MUST support email/password authentication | High | Users can create account with email |
| FR-042 | The app MUST store API keys securely in iOS Keychain | Critical | Keys encrypted, not exposed in logs |
| FR-043 | The app MUST sync library and progress across devices | High | Data appears on all logged-in devices |
| FR-044 | The app MAY allow anonymous local-only usage | Medium | App functional without account |

### Subscription

| ID | Requirement | Priority | Acceptance Criteria |
|----|-------------|----------|---------------------|
| FR-050 | The app MUST offer Free tier with 25 curated books | Critical | Curated books playable without payment |
| FR-051 | The app MUST offer Standard tier (BYOK) for user uploads | Critical | User books playable with own API keys |
| FR-052 | The app MUST offer Pro tier at $9.99/month | High | StoreKit subscription purchasable |
| FR-053 | The app MUST enforce usage limits per tier | High | Free: 5 asks/day, limits enforced |

---

## Non-Functional Requirements

### Performance

| ID | Requirement | Target | Measurement |
|----|-------------|--------|-------------|
| NFR-001 | App launch to Home screen | < 1.5 seconds | P95 on iPhone 12+, iOS 17+ |
| NFR-002 | First audio playback (cold) | < 5 seconds | P95 from tap to sound |
| NFR-003 | Resume playback (cached) | < 1 second | P95 from tap to sound |
| NFR-004 | Vector search for Ask | < 200ms | For books up to 200K words |
| NFR-005 | EPUB import processing | < 10 seconds | P95 for typical 80K word book |
| NFR-006 | Memory usage (active) | < 200MB | Peak during playback |
| NFR-007 | Memory usage (background) | < 50MB | While audio playing in background |
| NFR-008 | Battery (background playback) | < 5%/hour | iPhone 13, background audio only |

### Reliability

| ID | Requirement | Target |
|----|-------------|--------|
| NFR-010 | Position persistence | 100% (zero data loss) |
| NFR-011 | App crash rate | < 0.1% of sessions |
| NFR-012 | API error recovery | Retry 3x with backoff, graceful failure |
| NFR-013 | Offline playback | 100% for cached content |

### Security

| ID | Requirement | Implementation |
|----|-------------|----------------|
| NFR-020 | API key storage | iOS Keychain with kSecAttrAccessibleWhenUnlocked |
| NFR-021 | Network security | TLS 1.3 minimum for all connections |
| NFR-022 | Data encryption | User data encrypted at rest (Core Data + CloudKit) |
| NFR-023 | Authentication | OAuth 2.0 / Sign in with Apple |

### Accessibility

| ID | Requirement | Standard |
|----|-------------|----------|
| NFR-030 | VoiceOver support | All UI elements have meaningful labels |
| NFR-031 | Dynamic Type | Text scales with system settings (AX1-AX7) |
| NFR-032 | Color contrast | WCAG 2.1 AA (4.5:1 normal, 3:1 large text) |
| NFR-033 | Reduce Motion | Respect UIAccessibility.isReduceMotionEnabled |
| NFR-034 | Voice Control | All interactive elements voice-controllable |

### Scalability

| ID | Requirement | Target |
|----|-------------|--------|
| NFR-040 | Books per user | Up to 500 books |
| NFR-041 | Concurrent users | 10,000+ (backend) |
| NFR-042 | Embedding storage | Up to 5GB per device |
| NFR-043 | Audio cache | Configurable 100MB - 5GB |

---

## Features

### 1. EPUB Import & Processing

**Upload Flow:**
- User selects EPUB from Files app, iCloud, or Dropbox
- App immediately extracts metadata (title, author, cover art, chapters)
- Book appears in library within 1-2 seconds
- Background processing begins for TTS preparation

**EPUB Parsing:**
- Extract chapter structure and navigation (NCX/NAV)
- Preserve paragraph boundaries for precise position tracking
- Extract and store text content with structural markers
- Handle embedded images (display in companion view, skip in audio)

**Data Model - Book:**
```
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

---

### 2. Text-to-Speech with Streaming

**TTS Strategy:**
- Use OpenAI TTS API (`tts-1` for speed, `tts-1-hd` for quality)
- Default voice: `nova` (natural, clear) - user can choose others
- Generate audio paragraph-by-paragraph for granular caching
- Pre-generate 3-5 paragraphs ahead of playback position

**Streaming Architecture:**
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

**Audio Caching:**
- Store generated audio segments locally (Core Data + file system)
- Cache key: `{paragraphId}_{voiceId}_{speed}`
- Automatic cleanup of least-recently-used segments
- Max cache size: 500MB (configurable)

### Speech Performance Tagging

Transform flat text into expressive audio by preprocessing with performance cues.

**The Problem:**
Raw TTS reads everything the same way - dialogue, narration, action, all flat. Real audiobook narrators vary pace, add pauses, emphasize key moments.

**Solution: Intelligent Preprocessing Pipeline**

```
Raw Text → Analysis (Claude) → Tagged Text → TTS API → Expressive Audio
```

**1. ElevenLabs Tags (if using ElevenLabs)**

ElevenLabs supports rich speech synthesis markup:

```xml
<!-- Pauses -->
<break time="0.5s" />
<break time="1.5s" />  <!-- Chapter breaks, scene changes -->

<!-- Emphasis and emotion -->
"I never said that!" she <emphasis level="strong">screamed</emphasis>.

<!-- Pacing -->
<prosody rate="slow">The door creaked open...</prosody>
<prosody rate="fast">He ran through the corridor</prosody>

<!-- Whisper/style -->
<voice style="whispered">Don't let them hear us</voice>
<voice style="narrator">Chapter Three</voice>
```

**2. OpenAI TTS Preprocessing (current choice)**

OpenAI TTS doesn't support SSML, but responds well to text cues:

```
Original:  "Get out!" he shouted.
Enhanced:  "Get out!"... he shouted.

Original:  Chapter 5 The Discovery
Enhanced:  Chapter Five... The Discovery...

Original:  She paused. "I don't know."
Enhanced:  She paused... "I don't know."
```

Techniques that work:
- Ellipses (...) create natural pauses
- Em dashes (—) create dramatic breaks
- Spelling out numbers ("Chapter Five" not "Chapter 5")
- Line breaks before/after dialogue
- Punctuation adjustment for pacing

**3. Claude-Powered Analysis**

Before TTS, analyze each paragraph:

```
Prompt: Analyze this paragraph for speech performance. Identify:
- Dialogue (who's speaking, emotional state)
- Action sequences (pace: fast/normal/slow)
- Scene transitions (need pauses)
- Emphasis words
- Internal monologue vs narration

Paragraph: {text}
```

Response guides preprocessing:
```json
{
  "segments": [
    {"text": "The door slammed.", "type": "action", "pace": "fast"},
    {"text": "\"Who's there?\"", "type": "dialogue", "speaker": "Sarah", "emotion": "fearful"},
    {"text": "Silence.", "type": "narration", "pace": "slow", "pause_after": "1s"}
  ]
}
```

**4. Preprocessing Rules Engine**

Automatic transformations:

| Pattern | Transformation | Effect |
|---------|---------------|--------|
| Chapter headings | Add `...` after | Pause before content |
| Scene break (`* * *`) | Add 2s silence | Clear scene transition |
| Dialogue after action | Add `...` before | Beat before speaking |
| ALL CAPS | Lowercase + emphasis marker | Shouting without distortion |
| Ellipsis in text | Extend to `....` | Longer trailing pause |
| Question marks | Ensure rising intonation text | Natural questions |
| Lists/enumerations | Add micro-pauses | Clearer comprehension |
| Character names (first mention) | Slight pause after | Name registers |

**5. Voice Mapping for Dialogue (Advanced)**

Detect dialogue and vary voice:

```
Narration: voice="onyx", style="narrator"
Male dialogue: voice="echo", style="conversational"
Female dialogue: voice="nova", style="conversational"
Elderly character: voice="fable", rate=0.9
Child character: voice="shimmer", pitch=+10%
```

Requires:
- Character detection (Claude identifies speakers)
- Character database per book (built during import)
- Voice assignment UI (or auto-assign)

**6. Implementation Approach**

*Phase 1 (V1):* Basic preprocessing
- Automatic pause insertion (scene breaks, chapters)
- Ellipsis/punctuation enhancement
- Number spelling
- ~30% improvement in naturalness, zero extra API cost

*Phase 2:* Claude-assisted analysis
- Per-paragraph analysis during import (background)
- Store performance metadata with paragraph
- Apply during TTS generation
- Adds ~$0.10 per book for analysis

*Phase 3:* Voice mapping
- Character detection and assignment
- Multiple TTS calls per paragraph (dialogue vs narration)
- Significant immersion improvement for fiction
- Higher complexity and cost

**7. A/B Testing Quality**

Let users compare:
- "Classic" mode: Raw text → TTS
- "Enhanced" mode: Preprocessed → TTS
- Collect preference data to tune rules

**8. Pro Feature Opportunity**

Enhanced narration is a natural premium tier:

| Tier | Features |
|------|----------|
| **Free** | 25 curated books with basic TTS |
| **Standard** (BYOK) | Your books, basic preprocessing (pauses, numbers) |
| **Pro** | Claude-analyzed performance, multi-voice dialogue, emotional detection |

Pro justification:
- Noticeably better listening experience
- "Sounds like a real audiobook narrator"
- Worth paying for on books you care about
- Could be per-book upgrade or subscription

**Data Model - Audio:**
```
AudioSegment {
  id: UUID
  paragraphId: UUID
  voiceId: String
  speed: Float

  filePath: String  // Local file path
  duration: Duration
  generatedAt: Date
  lastAccessedAt: Date
  fileSize: Int
}
```

---

### 3. Playback & Position Tracking

**Position Precision:**
- Track position at word-level granularity
- Persist position on every pause, seek, or app background
- Store timestamp offset within current audio segment

**Playback State:**
```
PlaybackState {
  bookId: UUID
  chapterIndex: Int
  paragraphIndex: Int
  wordIndex: Int  // Word within paragraph
  audioOffset: TimeInterval  // Seconds into current segment

  playbackSpeed: Float  // 0.5x - 3.0x
  voiceId: String
  updatedAt: Date
}
```

**Sync Strategy:**
- Local-first: Core Data with immediate persistence
- Background sync to iCloud for cross-device continuity
- Conflict resolution: most recent timestamp wins

**Playback Controls:**
- Play/Pause
- Skip back 15s / forward 30s
- Chapter navigation
- Scrubber with chapter markers
- Sleep timer (15m, 30m, 45m, 1h, end of chapter)
- Speed control (0.5x to 3.0x)
- Voice selection

---

### 4. Navigation & Library

**Library View:**
- Grid or list view of imported books
- Sort by: recently opened, title, author, date added
- Search by title/author
- Progress indicator on each book cover

**Book Detail View:**
- Cover, title, author, description (from EPUB metadata)
- Reading progress (% and time remaining)
- Chapter list with individual progress
- "Continue Listening" prominent button
- Access to "Ask the Book" feature

**In-Player Navigation:**
- Chapter list overlay
- Scrubber shows chapter boundaries
- Tap chapter to jump (position saved before jump)
- "Return to bookmark" after jumping around

---

### 5. Ask the Book (AI Feature)

**Core Constraint:** The AI can ONLY discuss content from the book itself. No external knowledge, no speculation beyond the text.

**Architecture:**
```
┌─────────────┐     ┌──────────────┐     ┌─────────────┐
│   User      │────▶│   Context    │────▶│  Claude API │
│  Question   │     │  Builder     │     │  (Sonnet)   │
└─────────────┘     └──────────────┘     └─────────────┘
                           │
                    ┌──────▼──────┐
                    │  Embedding  │
                    │   Search    │
                    │  (Local)    │
                    └─────────────┘
```

**Retrieval Strategy:**
1. On book import, generate embeddings for each paragraph (OpenAI `text-embedding-3-small`)
2. Store embeddings locally in vector format
3. On question, embed the query and find top-k relevant paragraphs
4. Include relevant paragraphs in Claude prompt with chapter/position citations

**Spoiler Handling:**
```
SpoilerMode {
  case noSpoilers      // Only reference content before current position
  case askFirst        // Warn before revealing content ahead
  case allowSpoilers   // Can reference entire book
}
```

**Prompt Structure:**
```
You are a reading companion for "{book.title}" by {book.author}.

STRICT RULES:
1. ONLY discuss content from the provided excerpts below
2. NEVER make up events, characters, or plot points
3. ALWAYS cite the chapter when referencing content
4. If asked about something not in the excerpts, say "I don't see that in the parts of the book I can reference"
{if spoilerMode == .noSpoilers}
5. The reader is at Chapter {currentChapter}. Do NOT reveal anything after this point.
{/if}

RELEVANT EXCERPTS:
{retrieved_paragraphs_with_citations}

USER'S QUESTION:
{question}
```

**Response Format:**
- Answer the question using only book content
- Include inline citations: "In Chapter 3, when..."
- Offer to read the relevant passage aloud
- If content is ahead of reading position and spoilers disallowed, say: "I found relevant content, but it's in Chapter X which you haven't reached yet. Would you like me to reveal it anyway?"

**Data Model - Embeddings:**
```
ParagraphEmbedding {
  paragraphId: UUID
  embedding: [Float]  // 1536 dimensions for text-embedding-3-small
  generatedAt: Date
}
```

---

## Technical Architecture

### iOS App Structure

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

### Key Dependencies

- **EPUBKit** or **FolioReaderKit**: EPUB parsing
- **AVFoundation**: Audio playback
- **Core Data + CloudKit**: Persistence and sync
- **KeychainAccess**: Secure API key storage
- **Accelerate**: Vector similarity search (for embeddings)

### API Integrations

**OpenAI:**
- TTS: `POST /v1/audio/speech`
  - Model: `tts-1` (realtime) or `tts-1-hd` (quality)
  - Voices: alloy, echo, fable, onyx, nova, shimmer
  - Response: audio/mpeg stream

- Embeddings: `POST /v1/embeddings`
  - Model: `text-embedding-3-small`
  - Response: 1536-dimension vector

**Anthropic Claude:**
- Messages: `POST /v1/messages`
  - Model: `claude-sonnet-4-20250514`
  - System prompt with grounding rules
  - User message with retrieved context

---

## Curated Starter Library

25 public domain books bundled with the app. Sourced from Standard Ebooks (preferred - better formatting) and Project Gutenberg.

### Selection Criteria
- High quality, timeless works
- Diverse genres to appeal to different tastes
- Varied lengths (some short for quick wins, some epic)
- Strong opening chapters (hook users fast)
- Works well as audio (good prose rhythm)

### The Collection

**Science Fiction & Dystopia**
1. *1984* - George Orwell (included in designs)
2. *Brave New World* - Aldous Huxley
3. *The Time Machine* - H.G. Wells
4. *Frankenstein* - Mary Shelley
5. *The War of the Worlds* - H.G. Wells

**Literary Fiction**
6. *The Great Gatsby* - F. Scott Fitzgerald
7. *Pride and Prejudice* - Jane Austen
8. *Jane Eyre* - Charlotte Brontë
9. *The Picture of Dorian Gray* - Oscar Wilde
10. *Heart of Darkness* - Joseph Conrad

**Adventure & Mystery**
11. *The Count of Monte Cristo* - Alexandre Dumas
12. *Sherlock Holmes: A Study in Scarlet* - Arthur Conan Doyle
13. *Treasure Island* - Robert Louis Stevenson
14. *The Call of the Wild* - Jack London
15. *Around the World in Eighty Days* - Jules Verne

**Philosophy & Ideas**
16. *Meditations* - Marcus Aurelius
17. *The Art of War* - Sun Tzu
18. *Walden* - Henry David Thoreau
19. *The Prince* - Niccolò Machiavelli
20. *Thus Spoke Zarathustra* - Friedrich Nietzsche

**Horror & Gothic**
21. *Dracula* - Bram Stoker
22. *The Strange Case of Dr Jekyll and Mr Hyde* - R.L. Stevenson
23. *The Metamorphosis* - Franz Kafka

**Short & Accessible (Under 3 hours)**
24. *The Old Man and the Sea* - Ernest Hemingway
25. *Animal Farm* - George Orwell

### Implementation

**Bundling Strategy:**
- EPUBs bundled in app package (~50MB total)
- Pre-generated embeddings included (for Ask feature)
- Cover art included (high quality)
- Audio pre-generated and hosted on CDN (not bundled in app)

**Free Tier Audio Strategy (IMPORTANT):**

The 25 curated books have pre-generated audio hosted on Cloudflare R2/CDN:

```
Cost Breakdown:
- One-time generation: 25 books × ~$7.50/book = ~$188
- Storage: ~5GB compressed audio = ~$0.08/month
- Bandwidth: ~$0.00/GB (R2 free egress)
```

Users stream audio from CDN, no API key required for curated books.
This enables true "zero friction" experience for free tier.

**Audio Delivery:**
| Content Type | Audio Source | Cost to User |
|--------------|--------------|--------------|
| Curated books (Free tier) | CDN streaming | $0 |
| User uploads (Standard) | Generated via user's API key | User pays OpenAI |
| User uploads (Pro) | Generated via app's API key | Included in $9.99/mo |

**Home Screen Organization:**
```
"START HERE" (Featured)
  → 1984, Gatsby, Sherlock Holmes (3 diverse hooks)

"QUICK LISTENS" (Under 3 hours)
  → Animal Farm, Old Man and the Sea, Metamorphosis, Jekyll & Hyde

"DARK & HUMAN" (from your designs)
  → 1984, Brave New World, Dorian Gray, Heart of Darkness

"THINKERS, NOT LECTURERS"
  → Meditations, Walden, Art of War, The Prince, Zarathustra

"FAR OUT THERE"
  → Time Machine, War of the Worlds, Frankenstein, Dracula

"ADVENTURES AWAIT"
  → Monte Cristo, Treasure Island, Call of the Wild, Around the World
```

**First-Time Experience:**
1. User opens app → sees curated library immediately
2. Tap any book → player opens, TTS starts generating
3. No friction, no "add your first book" empty state
4. User's own books appear in "My Books" tab separately

### Legal Notes
- All titles pre-1928 (US public domain)
- Standard Ebooks versions preferred (better quality)
- Attribution included in book metadata
- No licensing fees or restrictions

### Storage & Size
- 25 EPUBs: ~50MB bundled
- 25 embedding sets: ~15MB bundled
- Total app size increase: ~65MB
- Acceptable for the instant-value tradeoff

---

## Visual Design System

Based on Figma designs. Dark theme with purple/lavender accents.

### Color Palette

```
Background:
  primary:    #1A1625    // Deep purple-black (main bg)
  secondary:  #252033    // Slightly lighter (cards, sections)
  elevated:   #2D2640    // Card backgrounds, input fields

Accent:
  primary:    #00D9C4    // Teal/cyan (CTAs, active states)
  secondary:  #E8D4F8    // Soft lavender (play button, highlights)
  muted:      #6B5B7A    // Muted purple (inactive icons)

Text:
  primary:    #FFFFFF    // Main text
  secondary:  #A89BB5    // Subtitles, metadata
  accent:     #00D9C4    // Links, active labels

UI Elements:
  divider:    #3D3352    // Subtle separators
  progress:   #00D9C4    // Progress bars
  shadow:     rgba(0,0,0,0.3)
```

### Typography

```
Font Family: SF Pro (system)

Hierarchy:
  screenTitle:   34pt, Bold      // "Home.", "My Books."
  sectionTitle:  13pt, Semibold  // "DARK & HUMAN", uppercase, letter-spacing
  bookTitle:     16pt, Medium    // Book titles in grid
  bodyText:      15pt, Regular   // Descriptions, content
  caption:       13pt, Regular   // Metadata, timestamps
  miniPlayer:    15pt, Semibold  // Now playing title
```

### Signature Elements

- **Teal dot after titles**: "Home." "My Books." - playful brand mark
- **Horizontal scroll sections**: Curated collections on Home
- **Rounded corners**: 16pt on cards, 24pt on buttons
- **Glassmorphism**: Mini player bar has subtle blur/transparency

### App Skins (Unlockable Themes)

Variety is the spice of life. Users unlock new skins as they engage with the app.

**Default Skin: "Midnight"** (the Figma design)
- Deep purple-black backgrounds
- Teal/cyan accents
- Lavender play button

**Unlockable Skins:**

| Skin | Unlock Condition | Vibe |
|------|------------------|------|
| **Midnight** | Default | Dark purple, teal accents |
| **Asteroids** | Finish 3 books | Retro arcade - true black, neon green |
| **Parchment** | Finish 1 book | Warm cream, sepia, old paper feel |
| **Noir** | Listen for 10 hours | Pure black, white text, red accents |
| **Ocean** | 7-day streak | Deep blues, aqua highlights |
| **Forest** | Finish 5 books | Dark greens, gold accents |
| **Sunrise** | Early bird (listen before 7am, 5x) | Warm oranges, soft yellows |
| **Terminal** | Ask 50 questions | Full terminal mode - see below |
| **Kindle** | Import 10 books | E-ink inspired, paper white, minimal |
| **Cosmos** | Finish a sci-fi book | Star field bg, purple nebula accents |
| **Gothic** | Finish a horror book | Deep burgundy, aged gold, dramatic |
| **Minimalist** | Listen at 2x speed for 5 hours | Pure white, black text, zero chrome |
| **Vintage** | Complete 25 hours | Muted browns, art deco touches |

**Asteroids Theme (Reference Design):**
```
Background:
  primary:    #0A0A0A    // True black
  secondary:  #111111    // Slightly lifted black
  elevated:   #1A1A1A    // Card backgrounds

Accent:
  primary:    #39FF14    // Neon green (arcade phosphor)
  secondary:  #39FF14    // Same green for consistency
  muted:      #1B5E20    // Darker green for inactive

Text:
  primary:    #FFFFFF    // White
  secondary:  #7CB342    // Muted green
  accent:     #39FF14    // Bright green links

UI:
  progress:   #39FF14    // Green scrubber
  icons:      #39FF14    // All icons in neon green
  dividers:   #222222    // Subtle dark lines
```

Vibe: Classic arcade cabinet, Atari, old-school terminal. The green-on-black is high contrast and easy on eyes in the dark. Appeals to retro gaming fans and developers.

**Terminal Skin (Full Terminal Mode):**

Not just colors - a complete UI transformation. The app becomes a terminal.

*Unlock: Ask 50 questions (power users only)*

**Home Screen:**
```
┌────────────────────────────────────────────┐
│ multiverse v1.2.0                     [JD] │
│ ------------------------------------------ │
│                                            │
│ $ ls ~/library                             │
│                                            │
│ > 1984.epub              [████████░░] 46%  │
│   brave-new-world.epub   [██░░░░░░░░] 12%  │
│   meditations.epub       [░░░░░░░░░░]  0%  │
│   gatsby.epub            [██████████] done │
│                                            │
│ $ multiverse play 1984 --resume            │
│ Loading chapter 4...                       │
│                                            │
│                                            │
│ ------------------------------------------ │
│ [~] home  [ls] books  [>_] discover  [id]  │
└────────────────────────────────────────────┘
```

**Player Screen:**
```
┌────────────────────────────────────────────┐
│ $ multiverse play 1984                     │
│ ------------------------------------------ │
│                                            │
│ GEORGE ORWELL                              │
│ 1984                                       │
│                                            │
│ Chapter 4 - The Ministry of Truth          │
│                                            │
│ STATUS: ▶ PLAYING                   [1.5x] │
│                                            │
│ [████████████████░░░░░░░░] 28:45 / -07:55  │
│                                            │
│ ------------------------------------------ │
│ COMMANDS:                                  │
│ [space] pause  [←] -15s  [→] +30s         │
│ [↑] speed+     [↓] speed-  [q] quit       │
│                                            │
│ $ ask> _                                   │
│                                            │
└────────────────────────────────────────────┘
```

**Ask Interface:**
```
┌────────────────────────────────────────────┐
│ $ ask "who is speaking right now?"         │
│                                            │
│ > Searching index...                       │
│ > Found 3 relevant passages                │
│ > Generating response...                   │
│                                            │
│ RESPONSE:                                  │
│ That's Syme, a philologist working on the  │
│ Newspeak dictionary. He first appeared in  │
│ Chapter 3.                                 │
│                                            │
│ CITATION:                                  │
│ > "Syme was a philologist, a specialist    │
│ >  in Newspeak..."                         │
│ > -- ch3.txt:142                           │
│                                            │
│ [j] jump to passage  [r] resume  [a] ask   │
│                                            │
│ $ _                                        │
└────────────────────────────────────────────┘
```

**Features unique to Terminal skin:**
- All text is monospace (SF Mono / Menlo)
- UI elements look like command output
- Blinking cursor on input fields
- "Scanning..." and "Loading..." animations
- Responses stream in character-by-character
- Chapter citations show as file paths (ch3.txt:142)
- Easter egg: Type actual commands that work
  - `ls` - list books
  - `pwd` - show current book/chapter
  - `grep "winston"` - search book
  - `man multiverse` - show help
  - `sudo rm -rf /` - "Nice try. Position saved."

**Keyboard Support (with external keyboard):**
- Full keyboard navigation works
- Tab between controls
- Type to search
- Vim-style hjkl navigation
- `/` to search
- `?` for quick "what happened?" ask

**The Nerd Flex:**
- Screenshot looks like you're reading in vim
- "Wait, is that a terminal audiobook player?"
- Functional AND aesthetic

**Hint toward CLI:**
- Footer occasionally shows: `brew install multiverse for the real thing`
- Typing `exit` shows: "Looking for the CLI? brew install multiverse"
- Creates curiosity, drives discovery

**Skin Components:**
```
Skin {
  id: String
  name: String

  // Colors
  backgroundPrimary: Color
  backgroundSecondary: Color
  backgroundElevated: Color
  accentPrimary: Color
  accentSecondary: Color
  textPrimary: Color
  textSecondary: Color

  // Optional overrides
  fontFamily: String?          // Most use system, some override
  buttonStyle: ButtonStyle     // rounded, sharp, pill
  iconSet: IconSet?            // Custom icons for some themes
  playerBackground: PlayerBg   // solid, gradient, blur, animated

  // Unlock
  unlockCondition: UnlockCondition
  unlockDescription: String    // "Finish your first book"
  isUnlocked: Bool
}
```

**Unlock Experience:**
1. User hits milestone
2. Subtle celebration (confetti? gentle haptic?)
3. "New skin unlocked: Parchment" toast
4. Skin automatically previewed for 5 seconds
5. "Keep it" or "Maybe later" - no pressure
6. Can always change in Settings → Appearance

**Skin Preview:**
- Settings shows all skins in a grid
- Locked skins are grayscale with lock icon
- Tap to see preview + unlock condition
- "12 more hours to unlock Ocean"

**Engagement Psychology:**
- Skins are visible progress ("I earned this")
- Non-paying users get something to work toward
- Encourages streaks, exploration, completion
- Shareable: "I just unlocked Gothic theme"

**Genre-Matched Unlocks:**
- Finish a mystery → unlock "Detective" skin (dark with magnifying glass motifs)
- Finish philosophy → unlock "Stoic" skin (marble textures, classical)
- Finish romance → unlock "Blush" skin (soft pinks, warm)

**Seasonal/Limited Skins:**
- "Spooky" - Available in October only
- "Cozy" - Winter holidays theme
- "Fresh" - Spring refresh
- Creates FOMO, return visits

**Pro Exclusive Skins:**
- 2-3 premium skins only for Pro subscribers
- "Luxury" - Rich blacks, gold foil accents
- "Aurora" - Animated northern lights background
- Subtle flex, additional Pro value

---

## Screen Specifications

### 1. Home Screen

**Layout:**
- Status bar (system)
- Header: "Home." (34pt bold) + teal dot + avatar (top right)
- Scrollable content with horizontal book carousels

**Sections:**
- Each section has uppercase label (e.g., "DARK & HUMAN")
- Horizontal scroll of book covers
- Book covers: ~120pt width, natural aspect ratio
- 3-4 visible per row with peek of next

**Mini Player Bar** (when book in progress):
- Fixed bottom position, above tab bar
- Book cover thumbnail (48pt)
- Title + time remaining ("1984" / "27h 46m left")
- Skip 30s button (circular, outlined)
- Play button (circular, filled lavender)
- Ask button (mic icon, teal circle)

**Tab Bar:**
- 4 tabs: Home, My Books, Discover, Profile
- Icons with labels
- Active state: teal icon + text
- Inactive state: muted purple

---

### 2. My Books Screen

**Layout:**
- Header: "My Books." + teal dot
- Add button: Teal circle with "+" (top right)
- Grid of uploaded books (2 columns)

**Empty State Book Card:**
- Placeholder with book icon
- "My Uploaded Book" / "Unknown Author"
- Used when EPUB lacks cover or metadata

**Book Card States:**
- Default: Cover image, title, author below
- In Progress: Progress ring overlay on cover
- Processing: Shimmer/loading state

**Mini Player:** Same persistent bar as Home

---

### 3. Player Screen

**Layout (full screen):**
- Collapsed navigation chevron (top left)
- Gradient background (purple tones matching cover)
- Large cover art (centered, ~280pt)
- Chapter title: "Chapter 1 - Introduction"
- Progress text: "46% read in this book"
- Scrubber bar with timestamps (28:45 / -07:55)
- Playback controls row

**Playback Controls:**
- Speed button (circular): "1x", "1.5x", etc.
- Chapter list (hamburger/list icon)
- Skip back 15s
- **Play/Pause** (large, centered, lavender fill)
- Skip forward 30s
- Sleep timer (moon icon)
- **Ask button** (mic icon, teal) - prominent!

**Scrubber:**
- Full width
- Teal fill for played portion
- Dot indicator at current position
- Time labels: elapsed (left), remaining with minus (right)

---

### 4. Ask Sheet (Bottom Sheet Modal)

**Trigger:** Tap mic button from player or mini player

**Layout:**
- Drag handle at top
- Close X (top right)
- Blurred cover image background (top portion)
- "Ask" title centered
- Subtitle: "Ask about what you've listened to"

**Scope Tabs:**
- Pill-style segmented control
- Options: "Recent" | "Chapter" | "Listened"
- Default: "Recent" (avoids spoilers)

**Predictive Quick Prompts:**

The app anticipates what you might want to ask based on context.

**How It Works:**

1. **Context-Aware Generation** (Real-time)
   - When Ask button tapped, Claude analyzes last 2-3 paragraphs
   - Generates 3-5 probable questions for this exact moment
   - Considers: character introductions, plot twists, complex concepts, ambiguous events

2. **Crowdsourced Insights** (Network Effects)
   - Track anonymized questions asked at each position: `{book_hash}:{chapter}:{paragraph}`
   - Cluster similar questions: "Who is Syme?" + "Who is this philologist?" = same intent
   - Show popular questions from other readers: "12 people asked..."
   - Creates "you're not alone" feeling

3. **User History** (Personalized)
   - Remember what types of questions you ask
   - If you often ask character questions → prioritize "Who is..."
   - If you ask plot questions → prioritize "What happened..."

**Example Prompt Generation:**

```
User position: 1984, Chapter 4, Paragraph 12
Last heard: "Syme had vanished. A morning came, and he was missing..."

Claude generates in background:
1. "Why did Syme disappear?" (plot event)
2. "Who was Syme again?" (character refresh)
3. "What does his disappearance mean?" (analysis)
4. "Will he come back?" (prediction - requires spoilers)

Crowdsourced data adds:
5. "What is vaporization?" (142 users asked similar, Ch 4-5)
```

**UI Display:**
```
┌─────────────────────────────────────────┐
│ Ask                                  ✕  │
│ Ask about what you've listened to       │
│ ----------------------------------------│
│ QUICK QUESTIONS:                        │
│                                         │
│ ┌─────────────────────────────────────┐ │
│ │ Why did Syme disappear?          ↗ │ │
│ └─────────────────────────────────────┘ │
│ ┌─────────────────────────────────────┐ │
│ │ Who was Syme again?              ↗ │ │
│ └─────────────────────────────────────┘ │
│ ┌─────────────────────────────────────┐ │
│ │ What is vaporization? (142 asked)↗ │ │
│ └─────────────────────────────────────┘ │
│                                         │
│ Or type your own question...            │
│ ┌─────────────────────────────────────┐ │
│ │ Ask a question...             [→]  │ │
│ └─────────────────────────────────────┘ │
└─────────────────────────────────────────┘
```

**Prompt Types:**

| Type | When Shown | Example |
|------|------------|---------|
| **Character ID** | New name mentioned | "Who is Syme?" |
| **Plot Recap** | After complex scene | "What just happened?" |
| **Concept Explain** | Technical/foreign term | "What is Newspeak?" |
| **Motive** | Character acts unexpectedly | "Why did Winston do that?" |
| **Connection** | Callback to earlier event | "When did they meet before?" |
| **Prediction** | Cliffhanger moment | "What happens next?" (spoiler alert) |
| **Emotion Check** | Dramatic moment | "How is Winston feeling?" |
| **Popular** | Crowdsourced | "What does doublethink mean?" (2.4K asked) |

**Smart Timing:**

Predictive generation happens:
- **On pause** - Background processing while audio paused
- **On Ask button tap** - Instant, already generated
- **After scene transitions** - Proactive "you might wonder..."
- **On confusing passages** - Detected by: re-listens, speed drops, pauses

**Spoiler Handling in Predictions:**

```
┌─────────────────────────────────────────┐
│ What happens to Winston?   ⚠️ Spoilers │
└─────────────────────────────────────────┘
```
- Mark questions that require future context
- Tapping shows spoiler warning
- Respects user's spoiler settings

**Cost Optimization:**

*Predictive generation adds API cost. Strategies:*

1. **Free Tier**: Generic prompts only ("What happened?", "Summarize")
2. **Standard (BYOK)**: Context-aware prompts using user's Claude API key
3. **Pro**: Full predictive + crowdsourced insights

Or:
- Cache predictions per paragraph during book import
- One-time cost per book, reused for all users

**Network Effects:**

The more people use Ask, the better the predictions become:
- "1 person asked..." (new territory)
- "12 people asked..." (you're not alone)
- "2.4K people asked..." (universal confusion point)

Creates community feeling without social features.

**Analytics Insight:**

Track prediction tap rate:
- Which generated questions get clicked?
- Trains model to generate better predictions
- "Plot questions tapped 3x more than character questions at this point"

**CarPlay Integration:**

Voice-first predictions:
- "Here are some things people often wonder about at this point..."
- Reads 3 predicted questions
- Say the number: "One" = asks first question

**Input Area:**
- Text field: "Ask a question..."
- Send button (teal arrow, right side)
- Helper text below: "Answers use quotes from what you've listened to"

**Empty State:**
- Chat bubble icon
- "Ask something to get started"

**Response State:**
- AI response in card with dark background
- Quoted passages in distinct style (indented, italic, lighter bg)
- Citation below quote: "Chapter 1 · 3:42" (tappable to jump)
- "Resume playback" button (full width, teal)

**Response Card Example:**
```
┌─────────────────────────────────────────┐
│ The Sprawl refers to the Boston-Atlanta │
│ Metropolitan Axis (BAMA), a massive     │
│ urban sprawl that stretches along the   │
│ east coast...                           │
│                                         │
│  ┌─────────────────────────────────┐   │
│  │ "The sky above the port was the │   │
│  │ color of television, tuned to   │   │
│  │ a dead channel."                │   │
│  │           Chapter 1 · 3:42  →   │   │
│  └─────────────────────────────────┘   │
└─────────────────────────────────────────┘
```

---

### 5. Discover Screen (Future)

Placeholder for curated/recommended content. Out of scope for V1.

---

### 6. Profile Screen (Future)

Settings, API keys, usage stats, preferences. Minimal for V1.

---

## User Flows

### First Launch
1. Welcome screen explaining the app
2. API key setup (OpenAI + Claude)
   - Deep link to API key pages
   - Secure storage in Keychain
3. Home screen with 25 curated starter books ready to play
4. My Books empty with "+" button for user uploads

### Import Book
1. Tap "+" button on My Books screen
2. File picker opens (iCloud, Files, Dropbox)
3. Select EPUB
4. Processing indicator (1-2 seconds)
5. Book appears in grid with cover (or placeholder)
6. Background: Embedding generation begins

### Start Listening
1. Tap book cover in My Books or Home
2. Player screen opens immediately
3. First paragraph audio generates (1-2s)
4. Playback begins
5. Mini player appears on other screens

### Ask the Book
1. Tap mic icon (player or mini player)
2. Ask sheet slides up from bottom
3. Scope defaults to "Recent" (no spoilers)
4. Type question or tap quick prompt
5. AI responds with grounded answer + citations
6. Tap citation to jump to that passage
7. Tap "Resume playback" to continue

### Resume After Break
1. Open app
2. Mini player shows last book at bottom
3. Tap play or tap mini player to expand
4. Playback resumes at exact position

---

## Authentication & Accounts

Users create accounts for sync, progress tracking, and Pro features.

### Account System

**Sign Up / Sign In:**
- Email + password (traditional)
- Sign in with Apple (preferred for iOS)
- Google Sign In (for cross-platform)
- Magic link (passwordless email)

**Why Accounts:**
1. **Cross-device sync** - iOS ↔ Terminal ↔ Future Android
2. **Position persistence** - Never lose your place
3. **Library sync** - Books available everywhere
4. **Pro subscription** - Managed across devices
5. **Unlocks sync** - Skins, achievements carry over
6. **Secure API keys** - Encrypted storage in cloud
7. **Ask history** - Reference past questions
8. **Crowdsourced data** - Anonymous question aggregation
9. **Usage tracking** - Cost estimates, budget limits

### What Syncs

```
User Account
├── Profile
│   ├── Email
│   ├── Display name
│   ├── Avatar (optional)
│   └── Joined date
│
├── Subscription
│   ├── Tier (Free, Standard, Pro)
│   ├── API keys (encrypted)
│   │   ├── OpenAI key
│   │   └── Anthropic key
│   └── Billing info
│
├── Library
│   ├── Books (metadata only)
│   │   ├── User-uploaded EPUBs
│   │   └── Curated books (references)
│   └── Custom collections
│
├── Progress
│   ├── Per-book position
│   │   ├── Chapter index
│   │   ├── Paragraph index
│   │   ├── Word offset
│   │   └── Audio timestamp
│   ├── Listening stats
│   │   ├── Total hours
│   │   ├── Books completed
│   │   ├── Current streak
│   │   └── Listening times
│   └── Bookmarks per book
│
├── Preferences
│   ├── Default voice
│   ├── Default speed
│   ├── Active skin
│   ├── Unlocked skins
│   ├── Spoiler settings
│   └── Notification prefs
│
├── Ask History
│   ├── Questions asked
│   ├── Responses (cached)
│   └── Favorite answers
│
└── Usage (for cost tracking)
    ├── TTS characters generated
    ├── Claude API calls
    └── Monthly spend estimate
```

### Sync Strategy

**Real-time Sync:**
- Position updates: Every pause, skip, or seek
- Playback state: When speed/voice changes
- Bookmarks: When added/removed

**Periodic Sync:**
- Library: On app launch, every 30 minutes
- Stats: Hourly
- Ask history: After each question

**Conflict Resolution:**
- Position: Most recent timestamp wins
- Library: Merge (union of books)
- Preferences: Per-device (don't sync active skin)
- Bookmarks: Merge by timestamp

**Offline Mode:**
- All data cached locally (Core Data)
- Changes queued when offline
- Sync on reconnect
- Show sync status indicator

### Account Settings Screen

```
Profile
  Jason Fried
  jason@37signals.com
  [Edit Profile]

Subscription
  ⭐ Pro Member
  $9.99/month · Renews Jan 15
  [Manage Subscription]

API Keys (Standard & Pro)
  OpenAI Key: sk-...J8K2 ✓ Valid
  [Edit Key]

  Anthropic Key: sk-ant-...X9L4 ✓ Valid
  [Edit Key]

  Usage This Month: $4.23
  [View Breakdown]

Library & Data
  42 books in library
  127 hours listened
  iCloud Sync: On
  [Manage Library]

Preferences
  Voice: Nova
  Speed: 1.25x
  Active Skin: Asteroids
  [Customize]

Privacy
  Contribute anonymous data: On
  Share questions for predictions: On
  [Privacy Policy]

Sign Out
```

### Backend Architecture

**Tech Stack:**
- **Auth**: Supabase Auth or Firebase Auth
- **Database**: PostgreSQL (Supabase) or Firestore
- **Storage**: S3/R2 for shared audio cache
- **API**: REST or GraphQL
- **Hosting**: Vercel/Railway/Fly.io

**Core Services:**

```
┌──────────────────────────────────────────┐
│              Client Apps                 │
│         iOS · Terminal · Future          │
└────────────┬─────────────────────────────┘
             │
             ▼
┌──────────────────────────────────────────┐
│            API Gateway                   │
│         (Auth, Rate Limiting)            │
└────────────┬─────────────────────────────┘
             │
      ┌──────┴──────┬──────────┬──────────┐
      ▼             ▼          ▼          ▼
┌─────────┐   ┌─────────┐  ┌──────┐  ┌───────┐
│  Auth   │   │  Sync   │  │ CDN  │  │ Queue │
│ Service │   │ Service │  │Audio │  │ Jobs  │
└─────────┘   └─────────┘  └──────┘  └───────┘
      │             │          │          │
      └─────────────┴──────────┴──────────┘
                     │
                     ▼
              ┌────────────┐
              │  Database  │
              │ PostgreSQL │
              └────────────┘
```

**Database Schema (Production-Ready):**

```sql
-- ==============================================
-- USERS
-- ==============================================
CREATE TABLE users (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  email text UNIQUE NOT NULL,
  email_verified boolean DEFAULT false,
  display_name text,
  avatar_url text,
  subscription_tier text NOT NULL DEFAULT 'free'
    CHECK (subscription_tier IN ('free', 'standard', 'pro')),
  subscription_expires_at timestamptz,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_subscription ON users(subscription_tier);

-- Row-Level Security
ALTER TABLE users ENABLE ROW LEVEL SECURITY;

CREATE POLICY users_own_data ON users
  FOR ALL USING (auth.uid() = id);

-- ==============================================
-- API KEYS (encrypted at rest)
-- ==============================================
CREATE TABLE api_keys (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  provider text NOT NULL CHECK (provider IN ('openai', 'anthropic')),
  key_encrypted text NOT NULL,        -- AES-256 encrypted
  key_hash text NOT NULL,             -- SHA-256 for validation without decrypt
  is_valid boolean DEFAULT true,
  last_validated_at timestamptz,
  created_at timestamptz DEFAULT now(),
  UNIQUE(user_id, provider)
);

CREATE INDEX idx_api_keys_user ON api_keys(user_id);

ALTER TABLE api_keys ENABLE ROW LEVEL SECURITY;

CREATE POLICY api_keys_own_data ON api_keys
  FOR ALL USING (auth.uid() = user_id);

-- ==============================================
-- USER BOOKS (library)
-- ==============================================
CREATE TABLE user_books (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  book_hash text NOT NULL,            -- SHA-256 of content for dedup
  title text NOT NULL,
  author text,
  cover_url text,
  source text NOT NULL DEFAULT 'uploaded'
    CHECK (source IN ('curated', 'uploaded')),
  word_count int,
  chapter_count int,
  added_at timestamptz DEFAULT now(),
  last_opened_at timestamptz,
  UNIQUE(user_id, book_hash)
);

CREATE INDEX idx_user_books_user ON user_books(user_id);
CREATE INDEX idx_user_books_hash ON user_books(book_hash);
CREATE INDEX idx_user_books_last_opened ON user_books(user_id, last_opened_at DESC);

ALTER TABLE user_books ENABLE ROW LEVEL SECURITY;

CREATE POLICY user_books_own_data ON user_books
  FOR ALL USING (auth.uid() = user_id);

-- ==============================================
-- READING PROGRESS (with spoiler tracking)
-- ==============================================
CREATE TABLE reading_progress (
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  book_id uuid NOT NULL REFERENCES user_books(id) ON DELETE CASCADE,
  chapter_index int NOT NULL DEFAULT 0,
  paragraph_index int NOT NULL DEFAULT 0,
  word_offset int NOT NULL DEFAULT 0,
  audio_offset float NOT NULL DEFAULT 0,
  furthest_chapter_reached int NOT NULL DEFAULT 0,  -- For spoiler protection
  furthest_paragraph_reached int NOT NULL DEFAULT 0,
  device_id text,                     -- Track which device updated
  updated_at timestamptz DEFAULT now(),
  PRIMARY KEY (user_id, book_id)
);

CREATE INDEX idx_progress_user ON reading_progress(user_id);
CREATE INDEX idx_progress_updated ON reading_progress(updated_at DESC);

ALTER TABLE reading_progress ENABLE ROW LEVEL SECURITY;

CREATE POLICY progress_own_data ON reading_progress
  FOR ALL USING (auth.uid() = user_id);

-- Trigger to update furthest_reached
CREATE OR REPLACE FUNCTION update_furthest_reached()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.chapter_index > NEW.furthest_chapter_reached OR
     (NEW.chapter_index = NEW.furthest_chapter_reached AND
      NEW.paragraph_index > NEW.furthest_paragraph_reached) THEN
    NEW.furthest_chapter_reached := NEW.chapter_index;
    NEW.furthest_paragraph_reached := NEW.paragraph_index;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_furthest_reached
  BEFORE INSERT OR UPDATE ON reading_progress
  FOR EACH ROW EXECUTE FUNCTION update_furthest_reached();

-- ==============================================
-- BOOKMARKS
-- ==============================================
CREATE TABLE bookmarks (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  book_id uuid NOT NULL REFERENCES user_books(id) ON DELETE CASCADE,
  chapter_index int NOT NULL,
  paragraph_index int NOT NULL,
  audio_offset float NOT NULL DEFAULT 0,
  note text,
  created_at timestamptz DEFAULT now()
);

CREATE INDEX idx_bookmarks_user_book ON bookmarks(user_id, book_id);
CREATE INDEX idx_bookmarks_created ON bookmarks(created_at DESC);

ALTER TABLE bookmarks ENABLE ROW LEVEL SECURITY;

CREATE POLICY bookmarks_own_data ON bookmarks
  FOR ALL USING (auth.uid() = user_id);

-- ==============================================
-- ASK HISTORY
-- ==============================================
CREATE TABLE ask_history (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  book_id uuid NOT NULL REFERENCES user_books(id) ON DELETE CASCADE,
  chapter_index int NOT NULL,
  paragraph_index int NOT NULL,
  question text NOT NULL,
  response text NOT NULL,
  tokens_used int,
  created_at timestamptz DEFAULT now()
);

CREATE INDEX idx_ask_history_user ON ask_history(user_id);
CREATE INDEX idx_ask_history_book ON ask_history(user_id, book_id);
CREATE INDEX idx_ask_history_created ON ask_history(created_at DESC);

ALTER TABLE ask_history ENABLE ROW LEVEL SECURITY;

CREATE POLICY ask_history_own_data ON ask_history
  FOR ALL USING (auth.uid() = user_id);

-- ==============================================
-- CROWDSOURCED QUESTIONS (anonymized)
-- ==============================================
CREATE TABLE popular_questions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  book_hash text NOT NULL,            -- Links to any copy of this book
  chapter_index int NOT NULL,
  paragraph_range_start int NOT NULL,
  paragraph_range_end int NOT NULL,
  question_cluster text NOT NULL,     -- Normalized/clustered question
  sample_questions text[],            -- Example phrasings
  ask_count int NOT NULL DEFAULT 1,
  last_asked_at timestamptz DEFAULT now(),
  UNIQUE(book_hash, chapter_index, question_cluster)
);

CREATE INDEX idx_popular_questions_book ON popular_questions(book_hash);
CREATE INDEX idx_popular_questions_position ON popular_questions(book_hash, chapter_index);
CREATE INDEX idx_popular_questions_count ON popular_questions(ask_count DESC);

-- No RLS - this is anonymous aggregated data

-- ==============================================
-- API USAGE TRACKING
-- ==============================================
CREATE TABLE api_usage (
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  date date NOT NULL,
  tts_characters int NOT NULL DEFAULT 0,
  tts_requests int NOT NULL DEFAULT 0,
  claude_input_tokens int NOT NULL DEFAULT 0,
  claude_output_tokens int NOT NULL DEFAULT 0,
  embedding_tokens int NOT NULL DEFAULT 0,
  estimated_cost_cents int NOT NULL DEFAULT 0,
  PRIMARY KEY (user_id, date)
);

CREATE INDEX idx_api_usage_user ON api_usage(user_id);
CREATE INDEX idx_api_usage_date ON api_usage(date DESC);

ALTER TABLE api_usage ENABLE ROW LEVEL SECURITY;

CREATE POLICY api_usage_own_data ON api_usage
  FOR ALL USING (auth.uid() = user_id);

-- ==============================================
-- UNLOCKED SKINS
-- ==============================================
CREATE TABLE user_unlocks (
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  unlock_type text NOT NULL CHECK (unlock_type IN ('skin', 'achievement')),
  unlock_id text NOT NULL,            -- e.g., 'asteroids', 'parchment'
  unlocked_at timestamptz DEFAULT now(),
  PRIMARY KEY (user_id, unlock_type, unlock_id)
);

CREATE INDEX idx_user_unlocks_user ON user_unlocks(user_id);

ALTER TABLE user_unlocks ENABLE ROW LEVEL SECURITY;

CREATE POLICY user_unlocks_own_data ON user_unlocks
  FOR ALL USING (auth.uid() = user_id);

-- ==============================================
-- USER PREFERENCES
-- ==============================================
CREATE TABLE user_preferences (
  user_id uuid PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  default_voice text DEFAULT 'nova',
  default_speed float DEFAULT 1.0
    CHECK (default_speed >= 0.5 AND default_speed <= 3.0),
  active_skin text DEFAULT 'midnight',
  spoiler_mode text DEFAULT 'noSpoilers'
    CHECK (spoiler_mode IN ('noSpoilers', 'askFirst', 'allowSpoilers')),
  contribute_anonymous_data boolean DEFAULT true,
  updated_at timestamptz DEFAULT now()
);

ALTER TABLE user_preferences ENABLE ROW LEVEL SECURITY;

CREATE POLICY user_preferences_own_data ON user_preferences
  FOR ALL USING (auth.uid() = user_id);
```

### Privacy & Security

**Encryption:**
- API keys encrypted at rest (per-user encryption key)
- Book content never uploaded (only metadata + hash)
- TLS for all API communication
- Passwords hashed with bcrypt/Argon2

**Data Privacy:**
- Crowdsourced questions are anonymized
- No PII in analytics
- Users can opt out of data sharing
- GDPR/CCPA compliant
  - Right to export data
  - Right to delete account
  - Data portability

**API Key Security:**
- Never logged or exposed in errors
- Stored encrypted with user-derived key
- Only decrypted on device for API calls
- Can be rotated at any time

**Anonymous Usage:**
- Optional: Use app without account (local-only)
- No sync, no crowdsourced features
- All data stays on device
- Can create account later to migrate data

### First Launch Flow (Quirky Edition)

Because onboarding should be fun, not boring.

**Screen 1: Welcome**
```
┌─────────────────────────────────┐
│                                 │
│    📚 → 🎧 → 🤯                 │
│                                 │
│  Turn any book into an          │
│  audiobook. With a really       │
│  good narrator.                 │
│                                 │
│  (And an AI that actually       │
│   remembers what happened.)     │
│                                 │
│       [Let's go] →              │
│                                 │
└─────────────────────────────────┘
```
*Swipe animation: book flies in, transforms to sound wave, mind explodes*

**Screen 2: The Hook**
```
┌─────────────────────────────────┐
│  Ever zone out while             │
│  listening to a book?            │
│                                 │
│  Come to 10 minutes later...    │
│                                 │
│  "Wait, who's that?"            │
│  "What just happened?"          │
│                                 │
│  Just tap Ask.                  │
│                                 │
│  [mic icon with pulse]          │
│                                 │
│  ← [Skip]        [I need this] →│
└─────────────────────────────────┘
```

**Screen 3: Sign Up (The Fun One)**
```
┌─────────────────────────────────┐
│  First things first...           │
│                                 │
│  Wanna save your spot?          │
│  (And sync across devices?)     │
│                                 │
│  🍎 [Sign In with Apple]        │
│                                 │
│  ✉️ [Email works too]           │
│                                 │
│                                 │
│  [Nah, just let me try it]     │
│  (No sync, totally fine)        │
│                                 │
└─────────────────────────────────┘
```

**Screen 4: Choose Your Adventure**
```
┌─────────────────────────────────┐
│  Pick your flavor.              │
│                                 │
│  ⭐ Free                        │
│  25 classics to start           │
│  No credit card required        │
│  [Start Free]                   │
│                                 │
│  🔑 Standard                    │
│  Bring your own API keys        │
│  You pay what you use           │
│  [I'm technical]                │
│                                 │
│  ✨ Pro · $9.99/mo              │
│  Premium voices & unlimited     │
│  [7 days free, then decide]    │
│                                 │
└─────────────────────────────────┘
```

**Screen 5: The Starter Kit**
```
┌─────────────────────────────────┐
│  We packed 25 books              │
│  for you to start.              │
│                                 │
│  [Shows 6 cover images]         │
│                                 │
│  1984, Gatsby, Dracula...       │
│  Classics that don't suck.      │
│                                 │
│  No download needed.            │
│  No wait time.                  │
│  Just tap and listen.           │
│                                 │
│       [Show me] →               │
│                                 │
└─────────────────────────────────┘
```
*Covers animate in with satisfying "thunk" sounds*

**Screen 6: The Secret**
```
┌─────────────────────────────────┐
│  One more thing...               │
│                                 │
│  There are hidden themes         │
│  throughout the app.            │
│                                 │
│  [Shows locked skin grid]       │
│                                 │
│  Finish books. Ask questions.   │
│  Build streaks.                 │
│                                 │
│  Unlock cool stuff.             │
│                                 │
│  (There may or may not be       │
│   a terminal version hidden     │
│   somewhere too...)             │
│                                 │
│       [Let's listen] →          │
│                                 │
└─────────────────────────────────┘
```

**Screen 7: Dive In**
```
┌─────────────────────────────────┐
│                                 │
│     Ready?                      │
│                                 │
│  [Animates book opening]        │
│                                 │
│  Pick something from the        │
│  Home screen and just...        │
│                                 │
│         start.                  │
│                                 │
│                                 │
│       [Enter App] →             │
│                                 │
└─────────────────────────────────┘
```
*Fades to Home screen with gentle animation*

**Personality Elements:**
- Copy is conversational, not corporate
- Micro-interactions: haptics on every tap
- Sounds: Paper rustle when swiping
- Easter egg: Swipe backward on Screen 1 shows "Impatient? We like it." → Skip to Screen 7
- Progress dots at bottom, but they're book spines
- No dark patterns, no forced decisions
- "Skip" always available
- Can revisit onboarding in Settings → "Take the tour again"

### Account Migration

For users who started without account:
```
Settings → Sign In
  ↓
"Sign in to sync your progress"
  ↓
Create account
  ↓
"Migrating your data..."
  ↓
Upload progress, library, bookmarks
  ↓
"All set! Your data syncs across devices now"
```

### Multi-Device Experience

**iPhone → Mac Terminal:**
1. Listen to 1984 on iPhone during commute
2. Pause at Chapter 4, timestamp 28:45
3. Get to desk, open terminal
4. `multiverse play 1984 --resume`
5. Starts exactly where iPhone left off

**Terminal → iPhone:**
1. Listening on Mac while coding
2. Need to leave, grab iPhone
3. Open app → mini player shows "Continue 1984"
4. Tap play → seamless pickup

Position syncs within ~2 seconds of pause/stop.

### Account Recovery

- Password reset via email
- "Sign in with Apple" handles recovery
- Export data before deletion
- 30-day grace period for deleted accounts

---

## Error Handling

### Error Scenarios & Recovery

| Scenario | Handling |
|----------|----------|
| TTS API failure | Retry 3x with exponential backoff, then show error with "Try Again" |
| Network offline | Queue TTS requests, use cached audio, show offline indicator |
| Invalid EPUB | Show specific error (e.g., "No text content found"), offer to delete |
| Claude API failure | Show "Ask feature temporarily unavailable", retry on next question |
| Storage full | Prompt to clear cache, offer to delete old books |
| API key invalid | Prompt to re-enter key with link to API page |

### Detailed Error Handling Strategy

**Principle: Never Block Core Functionality**

**TTS Generation Failure:**
1. Show toast: "Couldn't generate audio. Retrying..."
2. Retry 3x with exponential backoff (1s, 3s, 9s)
3. If all fail: Show "Generation failed. [Try Again] [Skip Paragraph]"
4. Log error for analytics
5. User can continue with cached content or skip

**Claude API Failure:**
1. Show in Ask sheet: "AI unavailable. Try again in a moment."
2. Don't retry automatically (avoid token waste)
3. Offer: "Try simpler response" (use local keyword search only)
4. Queue question to retry when online (optional v2)

**Sync Failure:**
1. Queue changes locally with timestamp
2. Show indicator: "Sync paused" (subtle, non-blocking)
3. Retry on next network state change
4. Never block playback
5. Position always saved locally first

**EPUB Parse Failure:**
1. Try lenient parsing mode (ignore malformed sections)
2. If still fails, show specific error:
   - "No text found - may be image-only PDF"
   - "Encrypted EPUB - DRM not supported"
   - "Corrupted file - can't read structure"
3. Offer: [Delete] [Try Another File]

**Network Offline:**
1. Continue playback of cached audio (100% reliable)
2. Queue any new TTS requests
3. Show subtle offline indicator
4. Hide "Ask" button or show "Requires internet"
5. Resume normal operation when online

---

## Offline Mode Specification

### What Works Offline

| Feature | Offline Support | Notes |
|---------|-----------------|-------|
| Library browsing | Full | All book metadata cached |
| Audio playback | Cached only | Can play any previously cached audio |
| Position tracking | Full | Syncs when back online |
| Book import | Full | EPUB stored locally |
| Ask the Book | No | Requires Claude API |
| Embedding generation | No | Requires OpenAI API |
| Account sync | Queued | Syncs when back online |

### Offline Indicators

**Status Bar Modes:**
- Green dot: Online, synced
- Yellow dot: Online, syncing
- Gray dot: Offline, playback-only mode

**Player Changes When Offline:**
- Ask button grayed with "Requires internet" tooltip
- "Download for offline" button prominent
- Show which chapters are cached vs. not

### Pre-Download for Offline

Users can pre-generate entire book for offline listening:

```
Settings → [Book] → Download for Offline
  ↓
Estimated size: 450MB
Estimated time: 15 minutes (WiFi recommended)
  ↓
[Download] [Cancel]
  ↓
Progress: Generating Chapter 3 of 24... ████░░ 45%
```

---

## Rate Limiting

### Ask the Book Limits

| Tier | Daily Limit | Hourly Limit | Implementation |
|------|-------------|--------------|----------------|
| Free | 5 questions | 3 questions | Hard limit, resets at midnight UTC |
| Standard (BYOK) | Unlimited | Unlimited | User pays their own costs |
| Pro | Unlimited | Unlimited | Included in subscription |

**When Limit Reached (Free):**
- Show: "Daily limit reached (5/5). Upgrade to Pro for unlimited."
- Display reset time: "Resets in 4 hours"
- Offer upgrade with one-tap purchase

### TTS Generation Limits

No hard limits (cost managed by caching), but abuse detection:
- If generating >100K characters/hour: Show warning
- "High usage detected. Verify playback isn't looping."
- Helps catch bugs, not restrict legitimate use

### Backend Rate Limiting

```
Redis key: ratelimit:ask:{user_id}:{date}
Increment on each request
TTL: 24 hours
Return current count in API response header: X-RateLimit-Remaining
```

---

## Legal & Compliance

### Privacy Policy Requirements

The app MUST include a comprehensive privacy policy covering:

**Data Collected:**
- Email address (account creation)
- Reading positions and progress
- API keys (encrypted, never logged)
- Questions asked (for improving Ask feature, anonymized)
- Usage analytics (listening time, features used)

**Third-Party Services:**
- OpenAI (TTS, embeddings) - user data sent for processing
- Anthropic (Claude) - questions and context sent for AI responses
- Supabase (authentication, sync)
- Cloudflare (CDN for audio)

**User Rights:**
- Access: Export all personal data (JSON format)
- Deletion: Delete account and all associated data
- Portability: Download reading progress, bookmarks
- Opt-out: Disable anonymous analytics contribution

### Terms of Service Requirements

**Acceptable Use:**
- Users responsible for content they import
- No sharing of API keys
- No automated/bulk usage beyond normal reading

**API Key Responsibilities:**
- User owns their API keys
- App never shares keys with third parties
- User responsible for their OpenAI/Anthropic charges

**Content Rights:**
- User owns their books (we store metadata only)
- Pre-generated audio for curated books owned by app
- User-generated audio owned by user

**Disclaimers:**
- AI responses may contain errors
- Service availability not guaranteed
- Third-party API terms apply

### GDPR Compliance

| Requirement | Implementation |
|-------------|----------------|
| Consent | Clear opt-in during signup |
| Data access | Settings → Export My Data |
| Data deletion | Settings → Delete Account (with 30-day grace) |
| Data portability | JSON export of all user data |
| Cookie consent | N/A (native app, no cookies) |

### CCPA Compliance

- "Do Not Sell My Data" - We don't sell data (disclose this)
- Right to know what data is collected
- Right to delete personal information
- Non-discrimination for exercising rights

### App Store Privacy Labels

Required disclosures for App Store:

**Data Linked to You:**
- Email address
- User ID
- Usage data

**Data Not Linked to You:**
- Crash data
- Performance data

**Data Used for Tracking:**
- None (we don't track across apps)

### Copyright Considerations

**User-Uploaded Content:**
- User warrants they have rights to content
- App does not verify copyright status
- Terms of Service places responsibility on user

**Shared Audio Cache (Future):**
- Legal consultation required before implementation
- TTS of copyrighted text may be derivative work
- V1: Only share audio for public domain (curated books)
- V2+: Consult IP attorney before expanding

---

## Storage Architecture

### Local Storage Breakdown

```
App Storage/
├── EPUBs/                    # No limit (user's books)
│   ├── {book_id}/
│   │   ├── book.epub        # Original file
│   │   ├── metadata.json    # Extracted metadata
│   │   └── chapters/        # Parsed chapter content
│
├── Audio/                    # Default 500MB, configurable 100MB-5GB
│   ├── {book_id}/
│   │   ├── {paragraph_id}_{voice}_{speed}.mp3
│   │   └── ...
│   └── .cache_manifest      # LRU tracking
│
├── Embeddings/               # No limit (kept indefinitely)
│   ├── {book_id}/
│   │   ├── embeddings.bin   # Float32 array
│   │   ├── metadata.json    # Model version, paragraph count
│   │   └── index.bin        # Paragraph ID mapping
│
└── CoreData/                 # SQLite database
    └── Multiverse.sqlite     # Books, progress, bookmarks
```

### Storage Estimates by Usage

| Usage Level | EPUBs | Audio Cache | Embeddings | Total |
|-------------|-------|-------------|------------|-------|
| Light (10 books) | 30MB | 100MB | 100MB | 230MB |
| Medium (50 books) | 150MB | 500MB | 500MB | 1.15GB |
| Heavy (200 books) | 600MB | 2GB | 2GB | 4.6GB |

### Embedding Storage Details

**Format:**
- Binary file with header + flat float32 array
- Pre-normalized vectors for fast cosine similarity
- 1536 dimensions × 4 bytes = 6,144 bytes per paragraph

**Size Calculation:**
- Typical book: 2,000 paragraphs × 6KB = ~12MB per book
- 100 books = ~1.2GB for embeddings

**Search Implementation:**
```swift
import Accelerate

func cosineSimilarity(query: [Float], embeddings: [[Float]]) -> [Float] {
    // Use vDSP_dotpr for SIMD-accelerated dot product
    // Memory-map embedding files for fast access
    // Target: <200ms for 2,000 paragraphs
}
```

### Cache Management

**Audio Cache (LRU):**
- Track last accessed time per segment
- When over limit, delete oldest segments first
- Never delete currently playing book
- User can manually clear in Settings

**Embeddings:**
- Never auto-deleted (regeneration is slow/costly)
- Only deleted when book is deleted
- Store model version; flag as outdated if OpenAI updates model

---

## Cost Management

TTS is the primary cost driver. Here are strategies to keep costs reasonable:

### TTS Cost Controls

**1. Smart Caching (Primary Strategy)**
- Cache all generated audio locally
- Never regenerate the same paragraph twice
- Cache survives app updates
- User can "pre-generate" a book (like downloading for offline)

**2. On-Demand Generation**
- Only generate audio for content being played
- Pre-buffer 3-5 paragraphs ahead (not entire chapters)
- User pays for what they actually listen to

**3. Quality Tiers**
- Default: `tts-1` ($0.015/1K chars) - good quality, 50% cheaper
- Premium: `tts-1-hd` ($0.030/1K chars) - opt-in for audiophiles
- User setting with clear cost implication

**4. Speed-Based Savings**
- At 1.5x speed, same audio covers more words
- Effectively reduces listening time = less audio needed ahead

**5. Skip Detection**
- If user skips forward, don't pre-generate skipped content
- Only generate when user actually plays

**6. Usage Visibility**
```
CostTracker {
  monthlyCharactersGenerated: Int
  monthlyClaraQueries: Int
  estimatedMonthlyCost: Decimal

  // Show in settings:
  // "This month: ~$4.20 in API usage"
}
```

**7. Budget Limits (Optional)**
- User can set monthly limit: $5, $10, $20, unlimited
- Warning at 80% of limit
- Pause TTS at limit (can still use cached audio)

### Ask-the-Book Cost Controls

**1. Context Window Management**
- Retrieve top 5 paragraphs, not 20
- Summarize long passages before sending to Claude
- Use `haiku` for simple questions, `sonnet` for complex

**2. Conversation Pruning**
- Don't send full chat history
- Summarize prior turns after 5 messages

**3. Rate Limiting**
- Soft limit: 10 questions/hour
- Shows "Thinking..." delay for 2 seconds (feels thoughtful, reduces spam)

### Cost Projection by User Type

| User Type | Books/Month | Questions | Monthly Cost |
|-----------|-------------|-----------|--------------|
| Casual | 1 partial | 10 | ~$3-5 |
| Regular | 1 full | 25 | ~$8-10 |
| Heavy | 2+ full | 50+ | ~$15-20 |

### Shared Audio Cache (Deduplication)

If users upload the same book, don't regenerate TTS - share the cached audio.

**How It Works:**

1. **Content Hashing**
   - When EPUB imported, generate SHA-256 hash of text content
   - Hash ignores metadata/formatting, only core text
   - Same book = same hash, regardless of source

2. **Cache Lookup Flow**
   ```
   User imports EPUB
         ↓
   Generate content hash
         ↓
   Check: Does audio exist for this hash?
         ↓
   YES → Download from CDN (fast, free)
   NO  → Generate via TTS API (slow, costs $)
         ↓
   Upload generated audio to CDN for next user
   ```

3. **Architecture**
   ```
   ┌─────────────┐     ┌──────────────┐     ┌─────────────┐
   │  iOS App    │────▶│  Audio CDN   │────▶│ R2/S3/Cloud │
   │             │     │  (Cloudflare)│     │  Storage    │
   └─────────────┘     └──────────────┘     └─────────────┘
                              │
                       ┌──────▼──────┐
                       │ Hash Index  │
                       │ (Database)  │
                       └─────────────┘
   ```

**Storage Structure:**
```
/audio/{content_hash}/
  ├── metadata.json     # voice, speed, paragraph count
  ├── embeddings.bin    # pre-computed for Ask feature
  └── paragraphs/
      ├── 0001.mp3
      ├── 0002.mp3
      └── ...
```

**Privacy Considerations:**
- Hash is one-way - can't reverse to get book content
- We see WHAT books are popular, not WHO is reading them
- Option: "Private mode" skips CDN, always generates fresh
- User uploads never include book text, only hash + generated audio

**Cost Impact:**
- Popular books: near-zero marginal cost after first user
- The 25 curated books: pre-generate and host = $0 ongoing
- Long tail books: still cost TTS, but then shared
- Estimated 80% of listens could hit cache (popular titles)

**Curated Books - Pre-Generated:**
- Generate all audio for 25 starter books before launch
- Host on CDN, included in "free tier"
- Users can listen immediately, no API key needed for these
- First taste is free, own books require API key

**Implementation Phases:**

*Phase 1 (V1 Launch):*
- Pre-generate + host 25 curated books only
- User uploads always generate fresh (no sharing)
- Simple, no backend complexity

*Phase 2:*
- Add hash-based CDN lookup for user uploads
- Upload generated audio after creation
- Requires lightweight backend (hash index)

*Phase 3:*
- Community contributions (users opt-in to share)
- Analytics on popular books
- Proactive pre-generation of trending titles

### Business Model: Three Tiers

| | **Free** | **Standard** | **Pro** |
|---|----------|--------------|---------|
| **Price** | $0 | BYOK (user's API costs) | $9.99/month |
| **Library** | 25 curated classics | + Your own books | + Your own books |
| **TTS Quality** | Pre-generated | Basic preprocessing | Enhanced narration |
| **Ask the Book** | Limited (5/day) | Unlimited (BYOK) | Unlimited + voice mode |
| **CarPlay** | Playback only | + Basic Ask | + Full voice Ask |
| **Narration** | Single voice | Single voice | Multi-voice dialogue |
| **Performance Tags** | Basic pauses | Basic pauses | Full Claude analysis |

**Why This Works:**

1. **Free tier hooks users** - 25 great books, zero friction, experience the core value
2. **Standard is fair** - Power users bring their own keys, pay actual costs
3. **Pro is worth it** - Enhanced narration is audibly better, justifies subscription

**Pro Feature Details:**
- Claude analyzes every paragraph for performance cues
- Dialogue gets character-appropriate voices
- Emotional beats detected and rendered
- Scene transitions feel cinematic
- "Sounds like Audible, not robot"

**Revenue Math:**
- 10,000 users
- 20% convert to Pro ($9.99/month)
- = $20,000 MRR
- Pro costs ~$2/user/month (extra Claude analysis)
- = $16,000 net MRR

**Upgrade Prompts (Non-annoying):**
- After finishing a curated book: "Loved it? Import your own books →"
- After 5 free Asks: "Want unlimited? Add your API key"
- When playing user book: "Try Pro narration on this chapter?" (one-time preview)

---

## Additional Ideas

### V1 Enhancements (Low Effort, High Value)

**1. Word-Level Highlighting (Follow Along Mode)**
- Display current paragraph text on player screen
- Highlight words as they're spoken (karaoke-style)
- Helps with comprehension, especially for dense material
- Toggle on/off in player settings

**2. Audio Bookmarks**
- Long-press play to drop a bookmark at current position
- Bookmarks appear as dots on scrubber
- List view of bookmarks with timestamp + surrounding text
- "What was that part about X?" → jump to bookmark

**3. "Previously On..." Chapter Summaries**

Auto-generated recaps when you return to a book or finish a chapter.

**When Chapter Completes:**
```
┌─────────────────────────────────────────┐
│  ✓ Chapter 3 Complete                   │
│  ----------------------------------------│
│                                         │
│  In this chapter:                       │
│                                         │
│  Winston meets Julia in secret and      │
│  they discuss their shared hatred of    │
│  the Party. She reveals she's not the   │
│  loyal Party member she appears to be.  │
│  They make plans to meet again.         │
│                                         │
│  Key moments:                           │
│  • Julia passes Winston a note          │
│  • "I love you" - the first rebellion   │
│  • They arrange a countryside meeting   │
│                                         │
│  [Continue to Chapter 4] →              │
│  [Take a break]                         │
│                                         │
└─────────────────────────────────────────┘
```

**When Resuming After Time Away:**
```
┌─────────────────────────────────────────┐
│  Welcome back to 1984                   │
│  ----------------------------------------│
│                                         │
│  Previously on your journey...          │
│                                         │
│  You're in Chapter 4, and here's what   │
│  you've heard so far:                   │
│                                         │
│  📍 Chapter 1-2                         │
│  Winston works at the Ministry of Truth │
│  rewriting history. He starts a secret  │
│  diary, a dangerous act of rebellion.   │
│                                         │
│  📍 Chapter 3 (most recent)             │
│  Winston and Julia's secret meeting.    │
│  She reveals she also hates the Party.  │
│                                         │
│  📍 You left off at:                    │
│  The countryside meeting, 28:45         │
│                                         │
│  [Resume] →    [Full recap]             │
│                                         │
└─────────────────────────────────────────┘
```

**"Previously On..." Triggers:**

| Trigger | Recap Shown |
|---------|-------------|
| Return after 24+ hours | Last chapter + current position |
| Return after 7+ days | Last 3 chapters, condensed |
| Start new chapter | Previous chapter summary |
| Jump backward in book | "You're going back to..." |
| First listen after import | "Starting fresh with..." |

**Recap Depth Options:**
```
[Quick (30 sec)] [Standard (2 min)] [Detailed (5 min)]
```
- Quick: 2-3 sentences
- Standard: Key plot points + characters (default)
- Detailed: Scene-by-scene breakdown

**Audio Recaps (Pro Feature):**
- "Read me in" - TTS narrates the recap
- While recap plays, show bullet points
- User can interrupt: "Got it, thanks" → jumps to resume
- Perfect for: driving, cooking, hands-free

**Recap Customization:**

Settings → Recaps:
- Show recaps: Always / After breaks / Never
- Recap length: Quick / Standard / Detailed
- Include spoiler warnings: Yes / No
- Audio recaps: On / Off (Pro only)
- Auto-play recaps: Yes / No

**Smart Condensing:**

For long breaks (7+ days), Claude creates tiered summary:
```
┌─────────────────────────────────────────┐
│  It's been a while...                   │
│  ----------------------------------------│
│                                         │
│  Last listened: 8 days ago              │
│                                         │
│  🎯 The story so far:                   │
│  Winston Smith lives in Oceania under   │
│  totalitarian rule. He starts a diary   │
│  and begins a secret relationship with  │
│  Julia, both acts of rebellion.         │
│                                         │
│  📖 You're 46% through                  │
│  Currently: Chapter 4                   │
│                                         │
│  💡 Characters to remember:             │
│  • Winston - protagonist, rebellious    │
│  • Julia - love interest, fellow rebel  │
│  • O'Brien - mysterious Inner Party     │
│  • Big Brother - the face of the Party  │
│                                         │
│  [Detailed recap] [Just resume]         │
│                                         │
└─────────────────────────────────────────┘
```

**Chapter Preview (Optional):**

Before starting next chapter:
```
┌─────────────────────────────────────────┐
│  Chapter 5 · The Golden Country         │
│  ----------------------------------------│
│                                         │
│  Coming up:                             │
│  Winston and Julia's relationship       │
│  deepens. (No spoilers!)                │
│                                         │
│  Length: ~45 minutes                    │
│  Tone: Romantic, tense                  │
│                                         │
│  [Start Chapter 5] →                    │
│                                         │
└─────────────────────────────────────────┘
```

**Recap History:**

Settings → Recap History
- See all chapter summaries
- Re-read any recap
- Share favorite summaries
- Export to notes

**Network Effects:**

Popular recap requests get cached:
- "150 people requested a recap here"
- Pre-generated, instant delivery
- Reduces API costs

**Integration with Ask:**

In Ask sheet:
- Quick button: "Recap recent chapters"
- Auto-suggests when you seem lost
- "You've asked 3 character questions - want a recap?"

**4. Quick Voice Notes**
- Tap-and-hold mic to record a voice memo
- Timestamped to current playback position
- Transcribed and searchable
- Great for: "Remember to look this up later"

**5. Share Quote Cards**
- Long-press on any citation in Ask responses
- Generate shareable image: quote + book cover + chapter
- Instagram/Twitter-ready formatting
- Subtle app branding

**6. Sleep Timer Improvements**
- "End of chapter" option (most requested)
- Gradual volume fade in final 30 seconds
- Optional: Resume 30 seconds before sleep point next time

**7. Playback Insights**
- Weekly listening time
- Streak tracking (listened X days in a row)
- Best listening times (when you listen most)
- Estimated completion date at current pace

### V2+ Features (More Complex)

**8. Character Voice Mapping**
- Detect dialogue in text (quotation marks)
- Assign different TTS voices to different characters
- User can customize: "Winston = onyx, Julia = nova"
- Significantly improves immersion for fiction

**9. "Remind Me" Feature**
- In Ask: "Who is O'Brien?"
- Response includes: "Want me to remind you when he appears again?"
- Proactive notification when that character/term comes up

**10. Companion Read Mode**
- Split screen: text + audio controls
- Synced scrolling as audio plays
- Tap any paragraph to jump audio there
- Great for study/annotation

**11. Apple Watch App**
- Play/pause, skip controls
- Current chapter display
- "Ask" via voice (Siri-style dictation)
- Haptic tap when chapter changes

**12. CarPlay Integration (Priority Feature)**

The "I zoned out" problem - you're driving, half-listening, and suddenly realize you have no idea what's happening. One big button fixes it.

**CarPlay Screen Layout:**
```
┌─────────────────────────────────────────┐
│                                         │
│         ┌───────────────────┐           │
│         │                   │           │
│         │    Book Cover     │           │
│         │                   │           │
│         └───────────────────┘           │
│                                         │
│          "Chapter 4 - The Party"        │
│                                         │
│    ┌─────┐    ┌─────┐    ┌─────┐       │
│    │ ◀◀  │    │ ▶▶  │    │ 🎤  │       │
│    │ 30s │    │ 30s │    │ ASK │       │
│    └─────┘    └─────┘    └─────┘       │
│                                         │
│         ┌─────────────────┐             │
│         │    ▶  PLAY      │             │
│         └─────────────────┘             │
│                                         │
└─────────────────────────────────────────┘
```

**The Big Ask Button:**
- Huge touch target (can't miss while driving)
- Tap once → pauses audio, starts listening
- Say: "What just happened?" / "Who is this person?" / "Recap the last few minutes"
- AI responds via TTS (reads answer aloud)
- Auto-resumes playback after response

**Voice-First Interaction:**
- No reading required - everything spoken
- AI answers are read aloud, not displayed
- "Do you want me to replay that section?" → voice confirm
- Siri-style beep when listening

**Quick Voice Commands:**
- "What's happening?" → 2-sentence summary of recent events
- "Who's talking?" → Identifies current speaker/POV
- "Recap" → Last 5 minutes summarized
- "Go back" → Replays last 2 minutes
- "Who is [name]?" → Character refresher

**Safety Considerations:**
- Minimal visual UI - glanceable only
- All responses are audio
- No text input while driving
- Large buttons, high contrast
- Responses kept short (under 30 seconds)

**Resume Intelligence:**
- After Ask response, offers: "Resume from where you zoned out, or continue from here?"
- Tracks the "last engaged point" (before the Ask)
- Can replay the section you missed, then continue

**13. Ambient Soundscapes**
- Optional background audio: rain, coffee shop, fireplace
- Volume independent of narration
- Genre-matched suggestions (rain for noir, etc.)

**14. Offline Mode**
- Pre-generate entire book audio
- Download progress indicator
- Estimated storage size shown
- Wi-Fi only option

**15. Import from URL**
- Paste link to free ebook (Project Gutenberg, etc.)
- App fetches and converts to EPUB
- Expands library beyond user's files

### Interaction Polish Ideas

**Gestures:**
- Swipe down on player to minimize to mini player
- Double-tap cover to toggle play/pause
- Two-finger swipe to adjust playback speed
- Shake to bookmark (accessibility)

**Haptics:**
- Subtle tap when chapter changes
- Success haptic when bookmark saved
- Gentle pulse during Ask "thinking" state

**Animations:**
- Cover art subtly pulses with audio waveform
- Smooth morph from mini player to full player
- Ask sheet quotes "type in" for dramatic effect
- Progress ring fills as book completes

---

## Future Vision: Beyond Books

The core interaction - "I zoned out, catch me up" - applies to any long-form content.

### The Pattern
```
Long-form content + Position tracking + Grounded AI = "What did I miss?"
```

### Expansion Opportunities

**Podcasts**
- Import RSS feed or audio file
- Whisper transcribes → embeddings generated
- "What were they arguing about?" / "Who's the guest?"
- Perfect for 3-hour interview podcasts
- CarPlay: "Summarize the last segment"

**YouTube / Video**
- Paste URL → download transcript (or Whisper it)
- Works great for lectures, documentaries, long essays
- "What was his main argument?" / "What evidence did she cite?"
- Could show relevant timestamp to jump back

**Lectures & Courses**
- Import lecture recordings
- "Explain that concept again" → finds and replays explanation
- Study mode: "Quiz me on this lecture"
- Connected to course materials (PDFs, slides)

**Meetings (with permission)**
- Record or import meeting audio
- "What did we decide about X?" → finds that discussion
- Action items extracted automatically
- "What did Sarah say about the timeline?"

**TV Series Recaps**
- "Previously on..." but interactive
- "Who is this character?" while watching
- "Wait, when did they meet?" → references earlier episode
- Spoiler-aware based on which episodes you've seen

### Unified Architecture

```
┌─────────────────────────────────────────────────────┐
│                  "Catch Me Up" Core                 │
├─────────────────────────────────────────────────────┤
│  Transcript/Text → Embeddings → Grounded Q&A       │
│  Position Tracking → Spoiler Awareness             │
│  Audio Playback → TTS Responses                    │
└─────────────────────────────────────────────────────┘
         │           │           │           │
    ┌────▼───┐  ┌────▼───┐  ┌────▼───┐  ┌────▼───┐
    │ Books  │  │Podcasts│  │ Video  │  │Meetings│
    │ (EPUB) │  │ (RSS)  │  │ (URLs) │  │ (Audio)│
    └────────┘  └────────┘  └────────┘  └────────┘
```

### Product Naming Ideas

If this expands beyond books:
- **Rewind** (taken, but the vibe)
- **Catch** ("Catch me up")
- **Thread** (follow the thread)
- **Recap**
- **Gist**

Or keep "Multiverse Book Club" for books, spin off others as separate apps sharing the same core engine.

### Why Start with Books

1. **Cleanest use case** - Text is already there, no transcription needed
2. **Proven market** - Audiobooks are a $5B+ market
3. **Long-form by nature** - Books are hours long, perfect for "catch me up"
4. **Emotional connection** - People care about books, want to engage deeper
5. **Solves real pain** - "I forgot what happened" is universal

Books first. Nail it. Then expand.

---

## Terminal Edition

A CLI version for developers who live in the terminal. No UI. Pure text.

### Why This Exists
- Developers spend 8+ hours in terminal
- Alt-tab to an app breaks flow
- Keyboard-driven is faster
- Runs over SSH on remote machines
- Pairs perfectly with tmux/screen
- "I want to listen while I code without leaving my editor"

### Installation
```bash
# Homebrew
brew install multiverse

# Or npm for the Node crowd
npm install -g @multiverse/cli

# Or cargo for Rustaceans
cargo install multiverse
```

### Core Commands
```bash
# Library
multiverse list                    # Show your books
multiverse add ~/books/1984.epub   # Import a book
multiverse info 1984               # Book details, progress

# Playback
multiverse play 1984               # Start/resume playback
multiverse pause                   # Pause
multiverse stop                    # Stop and save position

# Navigation
multiverse skip 30                 # Skip forward 30s
multiverse back 15                 # Skip back 15s
multiverse chapter next            # Next chapter
multiverse chapter 5               # Jump to chapter 5
multiverse seek 45:30              # Jump to timestamp

# Speed
multiverse speed 1.5               # Set playback speed
multiverse speed up                # Increment by 0.25x
multiverse speed down              # Decrement by 0.25x

# The magic
multiverse ask "what just happened?"
multiverse ask "who is O'Brien?"
multiverse ask "summarize this chapter"

# Status
multiverse status                  # Now playing, position, chapter
multiverse progress                # Overall book progress
```

### Interactive Mode (TUI)
```bash
multiverse tui
```

```
┌─────────────────────────────────────────────────────────────┐
│  MULTIVERSE · 1984 · George Orwell                          │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  Chapter 4 - The Ministry of Truth                          │
│                                                             │
│  ▶ Playing                                          1.5x    │
│                                                             │
│  ████████████████░░░░░░░░░░░░░░░░░░░░░░░░  28:45 / -07:55  │
│                                                             │
│  [space] pause  [←/→] skip  [↑/↓] speed  [a] ask  [q] quit │
│                                                             │
├─────────────────────────────────────────────────────────────┤
│  > ask: who is this character speaking?                     │
│                                                             │
│  That's Syme, a philologist working on the Newspeak        │
│  dictionary. He first appeared in Chapter 3 when Winston    │
│  met him in the canteen. He's described as enthusiastic     │
│  about destroying words.                                    │
│                       [Chapter 3 · 18:42] Press j to jump   │
└─────────────────────────────────────────────────────────────┘
```

### Keyboard Shortcuts (TUI Mode)
```
PLAYBACK
  space     Play/pause
  s         Stop
  ← / h     Skip back 15s
  → / l     Skip forward 30s
  [ / ]     Previous/next chapter
  0-9       Jump to 0%-90% of chapter

SPEED
  ↑ / k     Speed up 0.25x
  ↓ / j     Speed down 0.25x
  =         Reset to 1.0x

ASK
  a         Open ask prompt
  /         Search book (grep-style)
  ?         "What just happened?" (quick ask)
  w         "Who is speaking?" (quick ask)
  r         "Recap last 5 minutes"

NAVIGATION
  c         Chapter list
  b         Bookmarks
  i         Book info
  p         Progress stats

META
  t         Change theme (cycles: midnight → asteroids → terminal)
  q         Quit (saves position)
  :         Command mode (vim-style)
```

### Daemon Mode
```bash
# Start background daemon
multiverse daemon start

# Now control from anywhere
multiverse pause      # Works from any terminal
multiverse ask "..."  # Even over SSH

# Stop daemon
multiverse daemon stop
```

### Integration with Editors

**Neovim Plugin:**
```lua
-- In your init.lua
require('multiverse').setup({
  keymaps = {
    toggle = '<leader>mp',
    ask = '<leader>ma',
    skip_back = '<leader>m[',
    skip_forward = '<leader>m]',
  },
  status_line = true,  -- Show in lualine
})
```

**VS Code Extension:**
- Status bar shows current book/chapter
- Command palette: "Multiverse: Ask"
- Keyboard shortcuts configurable

**Tmux Integration:**
```bash
# In .tmux.conf - show now playing in status bar
set -g status-right '#(multiverse status --format=short)'
```

### Ask via Pipe
```bash
# Pipe questions
echo "summarize this chapter" | multiverse ask

# Use in scripts
SUMMARY=$(multiverse ask "what happened in chapter 3?" --format=text)

# JSON output for parsing
multiverse ask "list all characters" --format=json
```

### Config File
```yaml
# ~/.config/multiverse/config.yaml

api_keys:
  openai: ${OPENAI_API_KEY}      # Uses env var
  anthropic: ${ANTHROPIC_API_KEY}

playback:
  default_speed: 1.25
  skip_back: 15
  skip_forward: 30

tui:
  theme: terminal                 # or: midnight, asteroids
  vim_keys: true
  show_waveform: false

voice:
  default: nova
  quality: standard               # or: hd

library_path: ~/audiobooks/
cache_path: ~/.cache/multiverse/
```

### Why Terminal Users Will Love This
1. **Never leave the terminal** - Listen while you code
2. **Keyboard-driven** - No mouse needed
3. **Scriptable** - Integrate with your workflow
4. **SSH-friendly** - Listen on remote machines
5. **Low resource** - No Electron bloat
6. **Vim keys** - Feels native
7. **Pipe-friendly** - Unix philosophy

### Technical Implementation
- Built in Rust (fast, single binary)
- Audio: rodio or cpal for cross-platform playback
- TUI: ratatui for terminal UI
- Config: YAML or TOML
- IPC: Unix sockets for daemon mode

### Distribution
- Homebrew tap for macOS
- AUR package for Arch
- Snap/Flatpak for Linux
- Cargo crate
- NPM package (via wasm or native bindings)
- Single binary downloads (GitHub releases)

### Easter Egg Discovery (Hidden in iOS App)

The Terminal Edition is never advertised. You have to find it.

**Discovery Methods:**

1. **The Konami Code**
   - On player screen, swipe: ↑ ↑ ↓ ↓ ← → ← →
   - Screen flickers to terminal green
   - Shows: `brew install multiverse`
   - Disappears after 5 seconds

2. **Ask the Book**
   - Ask: "how do I use this in terminal?"
   - Or: "is there a CLI version?"
   - Or: "vim mode?"
   - AI responds: "Ah, a person of culture. Try `brew install multiverse` on your Mac."

3. **Seven Taps**
   - Settings → About → Tap version number 7 times
   - Terminal-style text appears with install instructions

4. **Terminal Skin Unlock**
   - When you unlock the "Terminal" skin (Ask 50 questions)
   - Unlock toast includes: "You might also like: brew install multiverse"

5. **Speed Reader**
   - Listen at 3x speed for 1 hour total
   - Unlocks achievement: "Speed Demon"
   - Achievement detail page has tiny footer: `~/.multiverse`

6. **The README**
   - Import an EPUB named "README.md" or "README.epub"
   - App shows: "Nice try. But seriously: brew install multiverse"

**The Lore:**
- Never mentioned on website, App Store listing, or marketing
- Only found by curious users and word of mouth
- Creates insider knowledge ("did you know...")
- Devs who find it feel seen
- Screenshots of discovery get shared on Twitter/HN

**When Discovered:**
```
┌─────────────────────────────────────────┐
│                                         │
│  > TERMINAL EDITION DETECTED            │
│                                         │
│  You found it.                          │
│                                         │
│  brew install multiverse                │
│                                         │
│  Same books. Same position sync.        │
│  No UI. Just vibes.                     │
│                                         │
│  [Copy to Clipboard]    [Dismiss]       │
│                                         │
└─────────────────────────────────────────┘
```

Displayed in monospace, terminal green on black, regardless of current theme.

---

## Future Considerations (Out of Scope for V1)

- Social features (book clubs, shared notes)
- Whisper integration for audio search ("find where they talked about...")
- Mac Catalyst / iPad optimization
- Widgets showing current book progress
- Integration with Goodreads/StoryGraph
- Family sharing of generated audio cache
- Podcast support (V2 candidate)
- Video/YouTube support (V2 candidate)
- Terminal edition (V2 candidate - separate product)

---

## Success Metrics

- Time from import to first audio: < 3 seconds
- Position persistence accuracy: 100% (never lose place)
- TTS quality rating: > 4.5/5 user satisfaction
- Ask feature grounding: 0 hallucinations (strict retrieval)
- App launch to playback resume: < 2 seconds

---

## Appendix: API Cost Estimates

**Per Book (avg 80,000 words):**
- TTS: ~500,000 characters × $0.015/1K = **$7.50** (tts-1)
- Embeddings: ~2,000 paragraphs × 500 tokens × $0.00002/1K = **$0.02**

**Per "Ask the Book" Query:**
- Claude: ~4,000 tokens context + response × $0.003/1K input + $0.015/1K output ≈ **$0.02-0.05**

**Monthly Cost (Active Reader):**
- 2 books/month: $15
- 50 questions/month: $1.50
- **Total: ~$16.50/month**
