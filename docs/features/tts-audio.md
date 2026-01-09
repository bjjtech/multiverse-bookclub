# Text-to-Speech & Audio Streaming

## Overview

Transform book text into natural-sounding audio using OpenAI's TTS API. Audio is generated paragraph-by-paragraph with smart streaming and caching to provide instant playback while minimizing API costs.

## TTS Strategy

### API Selection
- **Service**: OpenAI TTS API
- **Model**: `tts-1` (standard, fast) or `tts-1-hd` (premium quality)
- **Default Voice**: `nova` (natural, clear, neutral)
- **Available Voices**: alloy, echo, fable, onyx, nova, shimmer
- **Format**: MP3 (efficient, widely supported)
- **Sample Rate**: 24kHz (tts-1) or 48kHz (tts-1-hd)

### Granular Generation
- Generate audio **paragraph-by-paragraph**, not chapter or book at once
- Each paragraph = one API call = one audio file
- Enables precise position tracking and resume
- Allows caching at granular level
- Supports pause/resume without regeneration

### Pre-buffering
- Generate 3-5 paragraphs ahead of current playback position
- Monitor playback position and queue next paragraphs
- Cancel queued generation if user skips ahead
- Priority: current paragraph > next 3 > rest

## Streaming Architecture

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

**Flow:**
1. User starts playback
2. AudioQueueManager checks cache for current paragraph
3. If cached: Load from disk, play immediately
4. If not cached: Request from TTS API, show brief loading state
5. While playing, pre-generate next 3-5 paragraphs in background
6. Cache all generated audio locally

## Audio Caching

### Cache Strategy
- **Storage**: Core Data (metadata) + File System (audio files)
- **Cache Key**: `{paragraphId}_{voiceId}_{speed}`
- **Max Size**: 500MB (configurable)
- **Cleanup**: Least Recently Used (LRU) when size exceeded
- **Persistence**: Survives app restarts and updates

### Cache Structure
```
~/Library/Application Support/MultiverseBookClub/AudioCache/
├── {bookId}/
│   ├── {chapterId}/
│   │   ├── p0001_nova_1.0.mp3
│   │   ├── p0002_nova_1.0.mp3
│   │   └── ...
```

### Data Model
```swift
AudioSegment {
  id: UUID
  paragraphId: UUID
  voiceId: String        // e.g., "nova"
  speed: Float           // e.g., 1.0, 1.5

  filePath: String       // Local file path
  duration: Duration     // In seconds
  generatedAt: Date
  lastAccessedAt: Date   // For LRU cleanup
  fileSize: Int          // In bytes
}
```

## Speech Performance Tagging

Transform flat text into expressive audio by preprocessing with performance cues.

### The Problem
Raw TTS reads everything the same way - dialogue, narration, action sequences. Real audiobook narrators vary pace, add pauses, emphasize key moments.

### Solution: Preprocessing Pipeline

```
Raw Text → Analysis → Tagged Text → TTS API → Expressive Audio
```

### Phase 1: Basic Preprocessing (V1)

Automatic text transformations that work with OpenAI TTS:

| Pattern | Transformation | Effect |
|---------|---------------|--------|
| Chapter headings | Add `...` after | Pause before content |
| Scene break (`* * *`) | Add long pause markers | Clear scene transition |
| Dialogue after action | Add `...` before | Beat before speaking |
| ALL CAPS | Lowercase | Avoid distortion |
| Numbers in headings | Spell out | "Chapter Five" not "Chapter 5" |
| Ellipsis in text | Extend to `....` | Longer trailing pause |

**Example:**
```
Original:  "Get out!" he shouted. Chapter 5
Enhanced:  "Get out!"... he shouted... Chapter Five...
```

### Phase 2: Claude-Powered Analysis (Pro Feature)

Analyze each paragraph before TTS generation:

**Analysis Prompt:**
```
Analyze this paragraph for speech performance. Identify:
- Dialogue (who's speaking, emotional state)
- Action sequences (pace: fast/normal/slow)
- Scene transitions (need pauses)
- Emphasis words
- Internal monologue vs narration

Paragraph: {text}
```

**Response Structure:**
```json
{
  "segments": [
    {"text": "The door slammed.", "type": "action", "pace": "fast"},
    {"text": "\"Who's there?\"", "type": "dialogue", "speaker": "Sarah", "emotion": "fearful"},
    {"text": "Silence.", "type": "narration", "pace": "slow", "pause_after": "1s"}
  ]
}
```

Apply appropriate preprocessing based on analysis results.

### Phase 3: Multi-Voice Dialogue (Pro Feature, V2+)

Detect speakers and vary voices:

```
Narration: voice="onyx"
Male character: voice="echo"
Female character: voice="nova"
Elderly: voice="fable", rate=0.9
Child: voice="shimmer"
```

Requires:
- Character detection (Claude identifies speakers)
- Per-book character database
- Multiple TTS calls per paragraph
- Seamless audio stitching

## Playback Controls

### Speed Control
- Range: 0.5x to 3.0x
- Common presets: 1.0x, 1.25x, 1.5x, 2.0x
- Increment: 0.25x steps
- Implementation: AVAudioEngine time pitch adjustment (client-side)
- No re-generation needed for speed changes

### Voice Selection
- User can change voice in settings
- Affects all future TTS generation
- Does NOT invalidate existing cache (different cache keys)
- Allow per-book voice selection

## Cost Optimization

### Per-Character Pricing
- `tts-1`: $0.015 per 1,000 characters
- `tts-1-hd`: $0.030 per 1,000 characters

### Typical Book Costs
- Average book: 80,000 words ≈ 500,000 characters
- Standard quality: $7.50 per book
- HD quality: $15.00 per book

### Optimization Strategies
1. **Aggressive Caching** - Never regenerate same paragraph
2. **On-Demand Generation** - Only generate what user listens to
3. **Skip Detection** - Don't pre-generate if user skips forward
4. **Shared Cache** (V1.5+) - Multiple users share audio for same book
5. **Pre-Generation Option** - "Download book" generates all audio at once for offline

## Error Handling

| Error | Handling |
|-------|----------|
| **API Rate Limit** | Exponential backoff, queue requests |
| **Network Timeout** | Retry 3x, show "Generating audio..." |
| **API Failure** | Show error, offer "Try Again" button |
| **Offline Mode** | Play cached audio only, show "Offline" indicator |
| **Invalid API Key** | Prompt to re-enter in settings |
| **Quota Exceeded** | Show cost info, pause generation |

## Quality Settings

User configurable in Settings:

```
Audio Quality
  ○ Standard (tts-1)      $7.50 per book
  ● HD (tts-1-hd)         $15.00 per book

Pre-generation
  ○ Disabled              Generate as you listen
  ● 5 paragraphs ahead    Smooth playback
  ○ Full chapter          Download chapter before playing

Cache Management
  Max Cache Size: [500] MB
  [Clear Cache] (102 MB used)
```

## Related Specifications

- [playback-position.md](playback-position.md) - Syncing audio with position
- [epub-import.md](epub-import.md) - Source text extraction
- [../technical/api-integrations.md](../technical/api-integrations.md) - OpenAI API details
- [../monetization.md](../monetization.md) - Cost implications for business model
