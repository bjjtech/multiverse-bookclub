# Ask the Book (AI Feature)

## Overview

An AI companion that answers questions about what you're listening to - grounded strictly in book content, with citations, and spoiler-aware based on your position.

## Core Constraint

**The AI can ONLY discuss content from the book itself.**
- No external knowledge
- No speculation beyond the text
- No plot summaries from other sources
- Must cite exact passages

## How It Works

### Architecture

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

### Processing Flow

1. **Embedding Generation** (on book import)
   - Each paragraph → OpenAI `text-embedding-3-small`
   - 1536-dimension vector stored locally
   - Background process, non-blocking

2. **Question Received**
   - Embed user question with same model
   - Search for top 5 most similar paragraphs (cosine similarity)
   - Filter by spoiler mode (if enabled)

3. **Context Building**
   - Retrieve matched paragraphs with chapter/position metadata
   - Format with citations
   - Add to Claude prompt

4. **Response Generation**
   - Claude answers using ONLY provided excerpts
   - Includes inline citations ("In Chapter 3...")
   - Formats with markdown

5. **Display**
   - Show response with quoted passages
   - Citations are tappable to jump to that position
   - "Resume playback" button

## Spoiler Protection

### Spoiler Modes

```swift
enum SpoilerMode {
  case noSpoilers      // Only content before current position
  case askFirst        // Warn before revealing content ahead
  case allowSpoilers   // Can reference entire book
}
```

### Implementation

**No Spoilers Mode:**
```swift
// Filter paragraphs to only those before current position
let safeParag raphs = allResults.filter { paragraph in
  paragraph.globalWordIndex <= user.currentWordIndex
}
```

**Ask First Mode:**
If results include content ahead:
```
⚠️ I found relevant content, but it's in Chapter 7 which you
haven't reached yet (you're in Chapter 4). Would you like me to
reveal it anyway?

[Yes, tell me] [No, keep it safe]
```

## Claude Prompt Structure

```
You are a reading companion for "{book.title}" by {book.author}.

STRICT RULES:
1. ONLY discuss content from the provided excerpts below
2. NEVER make up events, characters, or plot points
3. ALWAYS cite the chapter when referencing content
4. If asked about something not in the excerpts, say:
   "I don't see that in the parts of the book I can reference"
5. Keep responses concise (2-3 paragraphs maximum)

{if spoilerMode == .noSpoilers}
SPOILER PROTECTION:
The reader is currently at Chapter {currentChapter}, paragraph {currentParagraph}.
Do NOT reveal anything that happens after this point.
{/if}

RELEVANT EXCERPTS:
---
Chapter {chapter}, Paragraph {index}:
"{excerpt}"
---
[... 4 more excerpts ...]

USER'S QUESTION:
{question}

Provide a helpful answer with inline chapter citations.
```

## Response Format

### Text Response
```
That's Syme, a philologist working on the Newspeak dictionary.
He first appeared in Chapter 3 when Winston met him in the
canteen. He's described as enthusiastic about destroying words
rather than creating them.

┌────────────────────────────────────────┐
│ "Syme was a philologist, a specialist │
│  in Newspeak..."                       │
│                                        │
│  Chapter 3 • 18:42  →                  │
└────────────────────────────────────────┘

Would you like to jump to that passage, or continue listening?
```

### Citation Format
- Chapter reference: "In Chapter 3..."
- Quoted passages in distinct card with light background
- Timestamp shown if available: "Chapter 3 • 18:42"
- Tappable to jump playback to that position

## Predictive Quick Prompts

Generate likely questions based on context:

### Context-Aware Generation
When Ask button tapped:
1. Analyze last 2-3 paragraphs with Claude
2. Generate 3-5 probable questions
3. Consider: character introductions, plot twists, complex concepts

### Example Prompts
```
┌─────────────────────────────────────┐
│ QUICK QUESTIONS:                    │
│                                     │
│ ┌─────────────────────────────────┐ │
│ │ Why did Syme disappear?      ↗ │ │
│ └─────────────────────────────────┘ │
│ ┌─────────────────────────────────┐ │
│ │ Who was Syme again?          ↗ │ │
│ └─────────────────────────────────┘ │
│ ┌─────────────────────────────────┐ │
│ │ What is vaporization? (142) ↗  │ │
│ └─────────────────────────────────┘ │
│                                     │
│ Or type your own question...        │
└─────────────────────────────────────┘
```

### Crowdsourced Insights (V1.5+)
- Track anonymized questions at each position
- Show popular questions: "142 people asked this"
- Creates "you're not alone" feeling
- Pre-generate answers for popular questions (caching)

## Data Model

### Embeddings
```swift
ParagraphEmbedding {
  paragraphId: UUID
  embedding: [Float]        // 1536 dimensions
  generatedAt: Date
}
```

### Ask History
```swift
AskHistoryEntry {
  id: UUID
  bookId: UUID
  chapterIndex: Int
  paragraphIndex: Int       // Position when asked
  question: String
  response: String
  citedParagraphs: [UUID]
  createdAt: Date
}
```

### Popular Questions (Backend)
```swift
PopularQuestion {
  bookHash: String
  positionRange: Range<Int> // e.g., paragraphs 100-110
  questionCluster: String   // Normalized question
  count: Int
  lastAsked: Date
}
```

## UI Components

### Ask Button
- **Location 1**: Player screen (prominent mic icon, teal)
- **Location 2**: Mini player (smaller mic icon)
- **Location 3**: CarPlay (voice-activated)

### Ask Sheet (Bottom Sheet)
- Drag handle at top
- Blurred cover image background
- "Ask" title
- Scope selector: Recent | Chapter | Listened | All
- Quick prompts section
- Text input with send button
- Conversation history

### Conversation View
- Scrollable message history
- User messages: right-aligned, minimal style
- AI responses: left-aligned, card style with citations
- Quoted passages: indented, italic, lighter background
- Tappable citations with arrow icon

## Cost Management

### Embedding Generation
- OpenAI `text-embedding-3-small`: $0.00002 per 1K tokens
- Average book (80K words ≈ 2K paragraphs): ~$0.02
- One-time cost per book
- Generated during import (background, non-blocking)

### Query Cost
- Embedding question: ~$0.0001 (negligible)
- Claude Sonnet: ~$0.003/1K input + $0.015/1K output
- Average query: 4K tokens context + 500 tokens response ≈ $0.02
- 50 questions/month ≈ $1.00

### Optimization Strategies
1. **Cache Popular Questions** - Same question at same position = cached answer
2. **Limit Context** - Top 5 paragraphs only (not 20)
3. **Rate Limiting** - 10 questions/hour (soft limit, no hard block)
4. **"Thinking..." Delay** - 2-second minimum response time (feels thoughtful, reduces spam)

## Voice Mode (CarPlay - V1.5+)

### How It Works
1. Tap Ask button in CarPlay
2. Audio pauses, mic activates
3. Say your question
4. Whisper transcribes (or iOS speech recognition)
5. Claude generates answer
6. TTS reads answer aloud
7. Auto-resumes playback after answer

### Voice Commands
- "What just happened?"
- "Who is this person?"
- "Recap the last few minutes"
- "What is [term]?"

### Safety
- Minimal visual UI
- All interaction via voice
- Responses kept short (< 30 seconds audio)
- Clear audio cues (beeps) for state changes

## Limitations & Guardrails

### What Ask CAN'T Do
- Answer questions about content not in the book
- Make predictions beyond the text
- Compare to other books or movies
- Provide opinions or reviews
- Discuss the author's intent (unless stated in text)

### Example Failures
```
Q: "Is this book better than Brave New World?"
A: "I can only discuss content from this book. I don't have information about other books."

Q: "What happens to Winston in the end?"
A: [If ahead of position] "That's in Chapter 20, which you haven't reached yet. Would you like me to reveal it anyway?"

Q: "Why did Orwell write this?"
A: "I can only discuss what's written in the book itself, not the author's intentions."
```

## Analytics

Track (with user consent):
- Questions per listening hour
- Question types (character, plot, concept, etc.)
- Citation jump rate (how often users tap citations)
- Predictive prompt tap rate
- Average response satisfaction (thumbs up/down)

## Related Specifications

- [CLAUDE.md](../CLAUDE.md) - Detailed Claude integration specifics
- [epub-import.md](epub-import.md) - When embeddings are generated
- [playback-position.md](playback-position.md) - How spoiler mode knows position
- [../technical/api-integrations.md](../technical/api-integrations.md) - API details
- [../design/screens.md](../design/screens.md) - Ask sheet UI mockups
