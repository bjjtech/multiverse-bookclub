# API Integrations

Multiverse Book Club integrates with three primary external APIs: OpenAI (for TTS and embeddings) and Anthropic Claude (for the Ask feature).

## OpenAI API

### Text-to-Speech (TTS)

**Endpoint**: `POST https://api.openai.com/v1/audio/speech`

**Purpose**: Generate natural-sounding audio from book text

**Models**:
- `tts-1` - Realtime, optimized for speed (~50% cheaper)
- `tts-1-hd` - High quality, better for audiophiles

**Voices**:
- `alloy` - Neutral, versatile
- `echo` - Warm, articulate
- `fable` - Expressive, storytelling
- `onyx` - Deep, authoritative
- `nova` - Clear, natural (default)
- `shimmer` - Bright, energetic

**Request Example**:

```json
{
  "model": "tts-1",
  "voice": "nova",
  "input": "It was a bright cold day in April, and the clocks were striking thirteen.",
  "response_format": "mp3",
  "speed": 1.0
}
```

**Response**: Binary audio stream (audio/mpeg)

**Pricing** (as of 2024):
- `tts-1`: $0.015 per 1K characters
- `tts-1-hd`: $0.030 per 1K characters

**Cost Estimation**:
- Average book: ~80,000 words ≈ 400,000 characters
- Cost per book (tts-1): ~$6.00
- Cost per book (tts-1-hd): ~$12.00

**Implementation Notes**:
- Generate paragraph-by-paragraph for granular caching
- Pre-buffer 3-5 paragraphs ahead of playback position
- Cache aggressively to avoid regeneration
- Support speed adjustment (0.5x to 3.0x)

### Embeddings

**Endpoint**: `POST https://api.openai.com/v1/embeddings`

**Purpose**: Generate vector embeddings for semantic search in Ask feature

**Model**: `text-embedding-3-small`
- 1536 dimensions
- Cost: $0.020 per 1M tokens
- Fast, high quality

**Request Example**:

```json
{
  "model": "text-embedding-3-small",
  "input": [
    "Winston Smith works at the Ministry of Truth.",
    "He secretly rebels against the Party by keeping a diary.",
    "Big Brother watches everything through telescreens."
  ]
}
```

**Response**:

```json
{
  "object": "list",
  "data": [
    {
      "object": "embedding",
      "index": 0,
      "embedding": [0.0023, -0.0089, 0.0156, ...]  // 1536 floats
    },
    ...
  ],
  "model": "text-embedding-3-small",
  "usage": {
    "prompt_tokens": 42,
    "total_tokens": 42
  }
}
```

**Pricing**:
- ~$0.02 per 1M tokens
- Average book: ~80K words ≈ 100K tokens
- Cost per book: ~$0.002 (essentially free)

**Implementation Notes**:
- Generate on EPUB import (background)
- Batch paragraphs for efficiency (up to 2048 tokens per request)
- Store locally in binary format
- Use Accelerate framework for fast cosine similarity search

## Anthropic Claude API

### Messages (Chat Completion)

**Endpoint**: `POST https://api.anthropic.com/v1/messages`

**Purpose**: Power the "Ask the Book" feature with grounded responses

**Model**: `claude-sonnet-4-20250514`
- Fast, cost-effective
- Strong reasoning and citations
- Good balance of speed and quality

**Request Example**:

```json
{
  "model": "claude-sonnet-4-20250514",
  "max_tokens": 1024,
  "system": "You are a reading companion for \"1984\" by George Orwell.\n\nSTRICT RULES:\n1. ONLY discuss content from the provided excerpts below\n2. NEVER make up events, characters, or plot points\n3. ALWAYS cite the chapter when referencing content\n4. If asked about something not in the excerpts, say \"I don't see that in the parts of the book I can reference\"\n5. The reader is at Chapter 4. Do NOT reveal anything after this point.\n\nRELEVANT EXCERPTS:\n[Chapter 1] Winston works at the Ministry of Truth, rewriting historical records...\n[Chapter 3] Winston meets Julia, who passes him a note...",
  "messages": [
    {
      "role": "user",
      "content": "Who is Julia and what does she do?"
    }
  ]
}
```

**Response**:

```json
{
  "id": "msg_123",
  "type": "message",
  "role": "assistant",
  "content": [
    {
      "type": "text",
      "text": "Julia is a character who appears in Chapter 3. She works in the Fiction Department and secretly passes Winston a note saying \"I love you.\" This is the beginning of their forbidden relationship and shared rebellion against the Party."
    }
  ],
  "model": "claude-sonnet-4-20250514",
  "stop_reason": "end_turn",
  "usage": {
    "input_tokens": 458,
    "output_tokens": 67
  }
}
```

**Pricing** (as of 2024):
- Input: $3.00 per 1M tokens
- Output: $15.00 per 1M tokens

**Cost per Question** (estimated):
- ~500 input tokens (context + question)
- ~100 output tokens (answer)
- Cost: ~$0.003 per question
- 100 questions: ~$0.30

**Implementation Notes**:
- Use vector search to find top 5 relevant paragraphs
- Include chapter citations in system prompt
- Respect spoiler mode (filter context by reading position)
- Cache frequent questions per book
- Rate limit: 5 questions/day for free tier

## API Key Management

### Storage

**iOS**:
```swift
import KeychainAccess

class APIKeyManager {
    private let keychain = Keychain(service: "com.multiverse.bookclub")
        .accessibility(.whenUnlocked)

    func store(key: String, for provider: APIProvider) throws {
        try keychain.set(key, key: provider.rawValue)
    }

    func retrieve(for provider: APIProvider) throws -> String? {
        try keychain.get(provider.rawValue)
    }
}
```

**Backend**:
- Encrypted at rest with AES-256
- Per-user encryption key derived from user password
- Never logged or exposed in errors
- Validation endpoint to check key validity

### Validation

Validate API keys on entry:

```swift
func validateOpenAIKey(_ key: String) async -> Bool {
    // Make a minimal request to verify key works
    // Use embeddings endpoint (cheapest)
    let request = EmbeddingRequest(
        model: "text-embedding-3-small",
        input: "test"
    )
    // Return true if 200, false if 401/403
}

func validateClaudeKey(_ key: String) async -> Bool {
    // Make a minimal request to verify key works
    let request = MessageRequest(
        model: "claude-sonnet-4-20250514",
        max_tokens: 10,
        messages: [Message(role: "user", content: "test")]
    )
    // Return true if 200, false if 401/403
}
```

## Error Handling

### Rate Limits

**OpenAI**:
- Tier 1: 500 requests/min, 200,000 tokens/min
- Tier 2+: Higher limits based on usage

**Anthropic**:
- Varies by plan
- Default: 50 requests/min

**Handling**:
- Exponential backoff on 429 errors
- Show user-friendly message
- Queue requests when rate limited

### Network Errors

```swift
enum APIError: Error {
    case networkError(Error)
    case invalidAPIKey
    case rateLimitExceeded(retryAfter: TimeInterval?)
    case serverError(statusCode: Int)
    case invalidResponse
}

func handleError(_ error: APIError) {
    switch error {
    case .networkError:
        // Show offline message, queue for retry
    case .invalidAPIKey:
        // Prompt user to check API key
    case .rateLimitExceeded(let retryAfter):
        // Show wait message, auto-retry
    case .serverError:
        // Log, show generic error
    case .invalidResponse:
        // Log, retry once
    }
}
```

### Fallback Strategies

1. **TTS Generation Fails**:
   - Show error to user
   - Don't block playback of cached content
   - Allow manual retry

2. **Embedding Generation Fails**:
   - Run in background, retry
   - Ask feature disabled until complete
   - Show progress indicator

3. **Claude Request Fails**:
   - Show friendly error message
   - Suggest checking network connection
   - Don't count against rate limit

## Cost Tracking

Track API usage per user:

```swift
struct APIUsage {
    var ttsCharacters: Int
    var ttsRequests: Int
    var embeddingTokens: Int
    var claudeInputTokens: Int
    var claudeOutputTokens: Int

    var estimatedCost: Decimal {
        let ttsCost = Decimal(ttsCharacters) / 1000 * 0.015
        let embeddingCost = Decimal(embeddingTokens) / 1_000_000 * 0.02
        let claudeCost = (Decimal(claudeInputTokens) / 1_000_000 * 3.0) +
                         (Decimal(claudeOutputTokens) / 1_000_000 * 15.0)
        return ttsCost + embeddingCost + claudeCost
    }
}
```

Display in Settings:
- "This month: ~$4.23 in API usage"
- Breakdown by service
- Budget alerts (optional)

## Security Best Practices

1. **Never log API keys** - Even in error messages
2. **Use HTTPS only** - No fallback to HTTP
3. **Rotate keys regularly** - Support key updates without data loss
4. **Validate inputs** - Sanitize text before API calls
5. **Rate limit locally** - Don't spam APIs
6. **Handle 401/403 gracefully** - Clear error messages

## Testing

### Mock Responses

For development and testing:

```swift
class MockTTSService: TTSService {
    func generateAudio(text: String, voice: String) async throws -> Data {
        // Return sample MP3 data
        return sampleAudioData
    }
}

class MockClaudeService: ClaudeService {
    func ask(question: String, context: [String]) async throws -> String {
        // Return canned response
        return "This is a mock answer for testing."
    }
}
```

### Integration Tests

Test with real APIs using test keys:
- Small text samples to minimize cost
- Verify response parsing
- Test error handling
- Validate caching behavior

## Related Documentation

- [iOS Architecture](./ios-architecture.md) - Client implementation
- [Backend Architecture](./backend-architecture.md) - Server-side management
- [Monetization](../monetization.md) - Cost management strategies
