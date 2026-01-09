# Playback & Position Tracking

## Overview

Never lose your place. Position tracking is precise to the word, persists across app restarts, and syncs seamlessly across devices.

## Position Precision

### Word-Level Granularity
- Track position at **word index** within paragraph
- Store audio timestamp offset within current segment
- Combined with chapter + paragraph index = exact position
- Supports "resume from exact word" on any device

### Why Word-Level?
- User might pause mid-sentence
- Skip buttons move by seconds, not paragraphs
- "What did I miss?" needs to replay from exact spot
- Sleep timer might cut off mid-paragraph

## Data Model

```swift
PlaybackState {
  bookId: UUID

  // Position
  chapterIndex: Int
  paragraphIndex: Int
  wordIndex: Int              // Word within paragraph
  audioOffset: TimeInterval   // Seconds into current audio segment

  // Settings
  playbackSpeed: Float        // 0.5x - 3.0x
  voiceId: String             // e.g., "nova"

  // Metadata
  updatedAt: Date             // For sync conflict resolution
  deviceId: String?           // Which device last updated
}
```

## Persistence Strategy

### Local First
- **Primary Storage**: Core Data with immediate writes
- **Write Triggers**:
  - Every 5 seconds during playback
  - On pause
  - On skip/seek
  - On app background
  - On app termination
- **Read**: On app launch, on book selection

### Cloud Sync (V1.0+)
- **Sync Service**: iCloud CloudKit or Supabase
- **Sync Frequency**:
  - Push: Immediately on position change
  - Pull: On app launch, every 30 seconds while active
- **Conflict Resolution**: Most recent timestamp wins
- **Offline Support**: Queue sync when offline, push on reconnect

## Playback Controls

### Core Controls
- **Play/Pause** - Tap large center button or mini player
- **Skip Back** - 15 seconds default (configurable)
- **Skip Forward** - 30 seconds default (configurable)
- **Scrubber** - Drag to any position in chapter
- **Chapter Navigation** - Previous/next chapter buttons

### Speed Control
- **Range**: 0.5x, 0.75x, 1.0x, 1.25x, 1.5x, 1.75x, 2.0x, 2.5x, 3.0x
- **UI**: Circular button showing current speed (e.g., "1.5x")
- **Tap to Increment**: Cycles through speeds
- **Long Press**: Show speed slider
- **Implementation**: AVAudioEngine time pitch (no re-generation)

### Sleep Timer
- **Presets**: 5m, 10m, 15m, 30m, 45m, 1h, End of Chapter
- **UI**: Moon icon button
- **Behavior**:
  - Fade out audio over final 30 seconds
  - Save position at exact stop point
  - Show notification: "Sleep timer ended. Resume listening?"
- **Resume Option**: "Resume 30s before sleep point" (user setting)

### Lock Screen Controls
- **Display**: Book cover, title, chapter, elapsed/remaining time
- **Controls**: Play/pause, skip back/forward, scrubber
- **Implementation**: MPNowPlayingInfoCenter + MPRemoteCommandCenter

## Position Sync Flow

### Cross-Device Scenario

**iPhone → iPad:**
1. User listens on iPhone during commute
2. Pauses at Chapter 4, paragraph 12, word 47, timestamp 28:45
3. Position syncs to cloud (< 2 seconds)
4. User opens iPad at home
5. App fetches latest position
6. Shows: "Continue from Chapter 4 • 28:45"
7. Tap play → resumes at exact position

### Conflict Resolution

If multiple devices update simultaneously:
```swift
if remoteState.updatedAt > localState.updatedAt {
  // Remote is newer, use it
  localState = remoteState
} else {
  // Local is newer, push to remote
  sync.push(localState)
}
```

### Sync Indicators
- **Synced**: Green checkmark (subtle, in settings)
- **Syncing**: Spinning indicator
- **Offline**: Orange dot, "Will sync when online"
- **Conflict**: Rare, auto-resolved by timestamp

## Scrubber Implementation

### Visual Design
- Full-width progress bar
- Chapter boundaries marked with subtle dividers
- Teal fill for played portion
- Gray for remaining
- Circular thumb at current position
- Time labels: `28:45` (elapsed) and `-07:55` (remaining with minus sign)

### Behavior
- **Drag**: Smooth scrubbing through audio
- **Tap**: Jump to that position
- **Long Press**: Show chapter markers as tappable dots
- **While Dragging**: Preview timestamp updates in real-time
- **On Release**: Jump to new position, update PlaybackState

### Chapter Markers
```
[━━━━━━━|━━━━━|━━━━━━━━|━━━━━|━━━━━━━━━]
 Ch 1   Ch 2  Ch 3    Ch 4  Ch 5
        ^
        You are here
```

## Resume Intelligence

### Smart Resume Points
- **Recent Pause** (< 1 hour ago): Resume exactly where left off
- **Long Break** (> 24 hours): Offer to "replay last 30 seconds"
- **Mid-Paragraph**: Resume from start of paragraph (user setting)
- **After Sleep Timer**: Offer to "resume 30s before you fell asleep"

### Resume UI
```
┌────────────────────────────────────┐
│ Welcome back to 1984               │
│                                    │
│ You're in Chapter 4 • 28:45        │
│                                    │
│ [Resume] [Replay last 30s]         │
└────────────────────────────────────┘
```

## Bookmarks

### Creating Bookmarks
- **Method 1**: Long-press on play button
- **Method 2**: Tap bookmark icon in player
- **Method 3**: Voice command (CarPlay): "Hey Siri, bookmark this"

### Bookmark Data
```swift
Bookmark {
  id: UUID
  bookId: UUID
  chapterIndex: Int
  paragraphIndex: Int
  audioOffset: TimeInterval

  note: String?              // Optional user note
  createdAt: Date
  lastAccessedAt: Date
}
```

### Bookmark UI
- Show as dots on scrubber (yellow/gold color)
- Tap bookmark dot to jump there
- Bookmark list in book detail view
- Each bookmark shows: Chapter, timestamp, surrounding text snippet
- Swipe to delete

## Position Accuracy Requirements

- **Save Latency**: < 500ms from pause to Core Data write
- **Sync Latency**: < 2 seconds from write to cloud (when online)
- **Resume Accuracy**: Within 0.5 seconds of saved position
- **Cross-Device Drift**: < 1 second discrepancy after sync
- **Offline Queue**: Unlimited (Core Data persisted)

## Edge Cases

| Scenario | Handling |
|----------|----------|
| **App crash during playback** | Last saved position (within 5s) |
| **Battery dies** | Core Data auto-saves, position preserved |
| **User deletes chapter ahead** | Position updates to nearest valid point |
| **Book re-imported** | Attempt to map old position to new structure |
| **Position beyond book end** | Reset to last paragraph |
| **Corrupted position data** | Fall back to start of last chapter |

## Analytics & Insights

Track (anonymized, opt-in):
- Average session duration
- Most common skip distances (to optimize defaults)
- Speed preferences by genre
- Chapter completion rates
- Sleep timer usage patterns

## Related Specifications

- [tts-audio.md](tts-audio.md) - Audio segment structure enables precise position
- [library-navigation.md](library-navigation.md) - UI for selecting books and chapters
- [../technical/backend-architecture.md](../technical/backend-architecture.md) - Sync service details
- [../design/screens.md](../design/screens.md) - Player screen layout
