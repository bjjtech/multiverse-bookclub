# Multiverse Book Club - Product Overview

## Vision

An iOS audiobook app that transforms user-provided EPUBs into high-quality audiobooks with natural TTS, streaming playback, precise position tracking, and an AI-powered "ask the book" feature grounded strictly in book content.

## Core Principles

1. **Fast to first audio** - Users should hear their book within seconds of uploading, not minutes.
2. **Never lose your place** - Position tracking is persistent, precise to the word, and survives app restarts.
3. **Grounded AI** - The "ask the book" feature only references actual book content with citations.
4. **Spoiler-aware** - AI respects the user's current reading position unless explicitly allowed to reveal ahead.

## Target Users

- **Casual Readers** - Want to consume books during commute, exercise, chores
- **Power Readers** - Read 2+ books/month, need position sync across devices
- **Curious Learners** - Like to pause and understand what they're hearing
- **Developers** - Live in terminal, want keyboard-driven audiobook experience

## Key Differentiators

| Feature | Multiverse | Traditional Audiobook Apps |
|---------|-----------|---------------------------|
| **Content** | Any EPUB you own | Only purchased titles |
| **Start Time** | 2-3 seconds | Instant (pre-recorded) |
| **Position Tracking** | Word-level precision | Chapter-level at best |
| **AI Companion** | Grounded in book text | None |
| **Spoiler Protection** | Position-aware | N/A |
| **Cost** | Pay-as-you-go or subscription | $15-30 per book |
| **Customization** | Voice, speed, performance tagging | Limited |

## Success Metrics

### Performance
- Time from import to first audio: **< 3 seconds**
- Position persistence accuracy: **100%** (never lose place)
- App launch to playback resume: **< 2 seconds**

### Quality
- TTS quality rating: **> 4.5/5** user satisfaction
- Ask feature grounding: **0 hallucinations** (strict retrieval)
- Position sync accuracy: **< 1 second drift** across devices

### Engagement
- Weekly active users: Track listening sessions
- Books completed per user: Measure engagement depth
- Ask feature usage: Questions per listening hour
- Retention: 7-day, 30-day, 90-day cohorts

### Business
- Free → Standard conversion: **15%** (API key setup)
- Standard → Pro conversion: **20%** (enhanced features)
- Monthly churn: **< 5%**
- Average listening hours/user: **> 10 hours/month**

## Roadmap Summary

### Phase 1: Foundation (V0.1)
- EPUB import and parsing
- Basic TTS streaming
- Core playback controls
- Local position persistence

### Phase 2: Core Features (V0.5)
- Ask the Book (Claude integration)
- Curated library (25 books)
- Mini player and navigation
- Visual design implementation

### Phase 3: Polish (V1.0)
- Account system and sync
- CarPlay integration
- Unlockable themes
- Cost tracking and limits

### Phase 4: Growth (V1.5+)
- Terminal edition
- Enhanced narration (Pro)
- Shared audio cache
- Widget and Apple Watch

## Platform Strategy

### iOS First
- Largest audiobook market
- Best TTS quality (OpenAI)
- SwiftUI for rapid development
- TestFlight for early feedback

### Terminal Edition
- Hidden easter egg for developers
- No marketing, word-of-mouth only
- Same backend, CLI interface
- Position sync with iOS

### Future Platforms
- Mac Catalyst (low effort from iOS)
- Android (if iOS proves traction)
- Web player (browser-based listening)

## Revenue Model

See [monetization.md](monetization.md) for details.

**Three Tiers:**
- **Free**: 25 curated classics, limited Ask
- **Standard**: BYOK, unlimited everything
- **Pro** ($9.99/mo): Enhanced narration, multi-voice dialogue

## Related Documents

- [OPENSPEC.md](OPENSPEC.md) - Complete specification (original)
- [ROADMAP.md](ROADMAP.md) - Detailed implementation plan
- [features/](features/) - Individual feature specifications
- [design/](design/) - Visual design and UX specifications
- [technical/](technical/) - Architecture and implementation details
- [future/](future/) - V2+ features and expansion plans
