# Backend Architecture

This document outlines the server-side architecture for Multiverse Book Club, supporting cross-device sync, account management, and shared audio caching.

## Tech Stack

- **Auth**: Supabase Auth or Firebase Auth
- **Database**: PostgreSQL (Supabase) or Firestore
- **Storage**: S3/R2 for shared audio cache
- **API**: REST or GraphQL
- **Hosting**: Vercel/Railway/Fly.io

## System Architecture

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

## Account System

### Authentication Methods

- Email + password (traditional)
- Sign in with Apple (preferred for iOS)
- Google Sign In (for cross-platform)
- Magic link (passwordless email)

### Why Accounts Are Required

1. **Cross-device sync** - iOS ↔ Terminal ↔ Future Android
2. **Position persistence** - Never lose your place
3. **Library sync** - Books available everywhere
4. **Pro subscription** - Managed across devices
5. **Unlocks sync** - Skins, achievements carry over
6. **Secure API keys** - Encrypted storage in cloud
7. **Ask history** - Reference past questions
8. **Crowdsourced data** - Anonymous question aggregation
9. **Usage tracking** - Cost estimates, budget limits

## Data Synced Across Devices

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

## Sync Strategy

### Real-time Sync

- **Position updates**: Every pause, skip, or seek
- **Playback state**: When speed/voice changes
- **Bookmarks**: When added/removed

### Periodic Sync

- **Library**: On app launch, every 30 minutes
- **Stats**: Hourly
- **Ask history**: After each question

### Conflict Resolution

- **Position**: Most recent timestamp wins
- **Library**: Merge (union of books)
- **Preferences**: Per-device (don't sync active skin)
- **Bookmarks**: Merge by timestamp

### Offline Mode

- All data cached locally (Core Data)
- Changes queued when offline
- Sync on reconnect
- Show sync status indicator

## Database Schema

### Users Table

```sql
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

ALTER TABLE users ENABLE ROW LEVEL SECURITY;

CREATE POLICY users_own_data ON users
  FOR ALL USING (auth.uid() = id);
```

### API Keys Table (Encrypted)

```sql
CREATE TABLE api_keys (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  provider text NOT NULL CHECK (provider IN ('openai', 'anthropic')),
  key_encrypted text NOT NULL,        -- AES-256 encrypted
  key_hash text NOT NULL,             -- SHA-256 for validation
  is_valid boolean DEFAULT true,
  last_validated_at timestamptz,
  created_at timestamptz DEFAULT now(),
  UNIQUE(user_id, provider)
);

CREATE INDEX idx_api_keys_user ON api_keys(user_id);

ALTER TABLE api_keys ENABLE ROW LEVEL SECURITY;

CREATE POLICY api_keys_own_data ON api_keys
  FOR ALL USING (auth.uid() = user_id);
```

### User Books Table

```sql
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
```

### Reading Progress Table

```sql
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
```

### API Usage Tracking

```sql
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
```

### User Unlocks (Skins/Achievements)

```sql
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
```

### User Preferences

```sql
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

## Privacy & Security

### Encryption

- **API keys**: Encrypted at rest (per-user encryption key)
- **Book content**: Never uploaded (only metadata + hash)
- **TLS**: All API communication
- **Passwords**: Hashed with bcrypt/Argon2

### Data Privacy

- Crowdsourced questions are anonymized
- No PII in analytics
- Users can opt out of data sharing
- GDPR/CCPA compliant:
  - Right to export data
  - Right to delete account
  - Data portability

### API Key Security

- Never logged or exposed in errors
- Stored encrypted with user-derived key
- Only decrypted on device for API calls
- Can be rotated at any time

### Anonymous Usage

- Optional: Use app without account (local-only)
- No sync, no crowdsourced features
- All data stays on device
- Can create account later to migrate data

## Rate Limiting

### Ask the Book Limits

| Tier | Daily Limit | Hourly Limit | Implementation |
|------|-------------|--------------|----------------|
| Free | 5 questions | 3 questions | Hard limit, resets at midnight UTC |
| Standard (BYOK) | Unlimited | Unlimited | User pays their own costs |
| Pro | Unlimited | Unlimited | Included in subscription |

**Redis Implementation:**

```
Redis key: ratelimit:ask:{user_id}:{date}
Increment on each request
TTL: 24 hours
Return current count in API response header: X-RateLimit-Remaining
```

## Shared Audio Cache

Future enhancement to deduplicate TTS generation.

### How It Works

1. **Content Hashing**
   - Generate SHA-256 hash of text content when EPUB imported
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

3. **Storage Structure**
   ```
   /audio/{content_hash}/
     ├── metadata.json     # voice, speed, paragraph count
     ├── embeddings.bin    # pre-computed for Ask feature
     └── paragraphs/
         ├── 0001.mp3
         ├── 0002.mp3
         └── ...
   ```

### Privacy Considerations

- Hash is one-way - can't reverse to get book content
- We see WHAT books are popular, not WHO is reading them
- Option: "Private mode" skips CDN, always generates fresh
- User uploads never include book text, only hash + generated audio

## Core Services

### Auth Service

- User registration and login
- Token management (JWT)
- Password reset
- Email verification

### Sync Service

- Real-time position updates
- Library synchronization
- Conflict resolution
- Offline queue management

### CDN Service

- Pre-generated audio for curated books
- Shared audio cache (future)
- Cover image hosting
- Asset delivery

### Queue Jobs

- Background embedding generation
- Audio pre-generation
- Usage analytics aggregation
- Cleanup of expired data

## Related Documentation

- [iOS Architecture](./ios-architecture.md) - Client-side implementation
- [API Integrations](./api-integrations.md) - External APIs
- [Monetization](../monetization.md) - Subscription tiers
