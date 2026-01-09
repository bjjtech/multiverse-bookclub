# Library & Navigation

## Overview

Browse your library, discover curated books, and navigate within books with ease. The interface is designed to get you from "I want to listen" to playback in under 3 taps.

## Library View

### Home Screen

**Purpose**: Discover and resume listening

**Layout**:
- Header: "Home." with teal dot
- Continue listening (if book in progress)
- Horizontal scrolling sections of curated books
- Mini player bar (fixed at bottom when playing)

**Sections**:
```
CONTINUE LISTENING
  → Current book with progress ring

START HERE (Featured)
  → 1984, Gatsby, Sherlock Holmes

QUICK LISTENS (Under 3 hours)
  → Animal Farm, Old Man and the Sea, Jekyll & Hyde

DARK & HUMAN
  → 1984, Brave New World, Dorian Gray

THINKERS, NOT LECTURERS
  → Meditations, Walden, Art of War

FAR OUT THERE
  → Time Machine, Frankenstein, Dracula
```

### My Books Screen

**Purpose**: Access your uploaded books

**Layout**:
- Header: "My Books." with teal dot
- Add button (teal circle with "+") in top right
- 2-column grid of book covers
- Each card shows:
  - Cover image (or placeholder if missing)
  - Title below
  - Author in smaller text
  - Progress ring overlay (if started)

**Empty State**:
```
┌────────────────────────────────┐
│                                │
│         📚                     │
│                                │
│   No books yet.                │
│   Tap + to add your first book │
│                                │
└────────────────────────────────┘
```

**Book Card States**:
- Default: Cover + metadata
- Processing: Shimmer animation, "Importing..."
- In Progress: Progress ring (0-100%)
- Completed: Checkmark badge
- Error: Red border, "Tap to retry"

## Mini Player

**Purpose**: Control playback from anywhere in app

**Position**: Fixed at bottom, above tab bar

**Components**:
- Book cover thumbnail (48pt square)
- Title + time remaining ("1984" / "27h 46m left")
- Skip 30s button (circular, outlined)
- Play/Pause button (circular, filled lavender)
- Ask button (mic icon, teal circle)

**Behavior**:
- Tap anywhere on bar (except buttons) → expand to full player
- Swipe down on player → minimize to mini player
- Visible on all screens except full player
- Smooth animation when showing/hiding

## Book Detail View

**Access**: Tap book cover from library

**Layout**:
- Large cover art at top
- Title (large, bold)
- Author
- Description (if available from EPUB metadata)
- Progress: "46% complete • 12h 30m remaining"
- Chapter list (scrollable)
- Buttons:
  - "Continue Listening" (prominent, teal)
  - "Start from Beginning"
  - "Ask the Book"
  - "Share" (export or recommend)

**Chapter List**:
```
1. Chapter One - The Beginning     ✓
2. Chapter Two - The Discovery     ✓
3. Chapter Three - The Encounter   ▶ 46%
4. Chapter Four - The Revelation
5. Chapter Five - The Decision
...
```

- Tap chapter → jump to that chapter
- Progress indicator for current chapter
- Checkmark for completed chapters

## Player Screen

Full-screen immersive player (see [design/screens.md](../design/screens.md) for mockups)

### Layout
- Collapsed chevron (top left) → return to library
- Gradient background (colors from cover)
- Large cover art (centered, ~280pt square)
- Chapter title: "Chapter 4 - The Ministry"
- Progress text: "46% read in this book"
- Scrubber bar with timestamps
- Playback controls row
- Ask button (prominent)

### Playback Controls
```
[Speed]  [Chapters]  [◀ 15s]  [▶▶ PLAY]  [30s ▶]  [Sleep]  [🎤 Ask]
```

- Speed: Circular button, shows current ("1.5x")
- Chapters: List icon, opens chapter selector
- Skip Back: 15s (default)
- Play/Pause: Large, centered, lavender fill
- Skip Forward: 30s (default)
- Sleep Timer: Moon icon
- Ask: Mic icon, teal

### Scrubber
- Full width progress bar
- Chapter markers as subtle vertical lines
- Elapsed time (left): "28:45"
- Remaining time (right): "-07:55" (with minus sign)
- Drag thumb to seek
- Tap bar to jump

## Navigation Patterns

### Book Selection → Playback
```
Tap book cover
    ↓
Player opens immediately
    ↓
First paragraph generates (1-2s)
    ↓
Playback begins
```

**Total time: ~2-3 seconds**

### Chapter Navigation
```
Tap Chapters button
    ↓
Chapter list overlay
    ↓
Tap chapter
    ↓
Position saved
    ↓
Jump to chapter start
    ↓
Playback resumes
```

### Quick Resume
```
Open app
    ↓
Mini player visible at bottom
    ↓
Tap Play button
    ↓
Resumes from exact position
```

## Tab Bar

**4 Tabs**:
1. **Home** - Curated collections
2. **My Books** - User library
3. **Discover** - Placeholder for V2 (recommendations, trending)
4. **Profile** - Settings, API keys, stats

**Active State**: Teal icon + label
**Inactive State**: Muted purple icons

## Search (V1.5+)

### Library Search
- Search bar at top of My Books
- Real-time filtering by title/author
- "No results" with option to import new book

### In-Book Search
- Search within current book's text
- Results show: Chapter, paragraph snippet, match count
- Tap result → jump to that position
- Integration with Ask: "Find where they discussed X"

## Collections (V2+)

User-created collections:
- "Currently Reading"
- "Want to Listen"
- "Favorites"
- "Work Books" / "Fiction" / "Non-Fiction"

Drag books to add to collections.

## Progress Indicators

### Book Card
- Circular progress ring around cover (subtle)
- 0% = no ring
- 1-99% = partial arc (teal)
- 100% = complete circle with checkmark

### Chapter List
- Checkmark for completed chapters
- Percentage for current chapter
- Empty for unstarted chapters

### Overall Stats (Profile)
- Total hours listened
- Books completed
- Current streak (days)
- Favorite genre (most-listened category)

## Gestures

- **Swipe down on player** → Minimize to mini player
- **Swipe up on mini player** → Expand to full player
- **Long press book cover** → Quick actions (delete, share, re-import)
- **Double-tap cover in player** → Play/pause
- **Two-finger swipe left/right** → Previous/next chapter

## Accessibility

- VoiceOver support for all controls
- Dynamic Type for text scaling
- High contrast mode support
- Reduce Motion: Disable cover animations
- Haptic feedback for all interactions

## Related Specifications

- [design/screens.md](../design/screens.md) - Detailed screen mockups
- [design/visual-system.md](../design/visual-system.md) - Colors, typography, spacing
- [playback-position.md](playback-position.md) - Position persistence
- [ask-the-book.md](ask-the-book.md) - Ask sheet UI
