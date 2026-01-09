# Themes & Skins System

Multiverse Book Club features an unlockable theme system that rewards engagement and adds variety to the experience. Users can earn new visual themes by finishing books, building streaks, and using features.

## Philosophy

Variety is the spice of life. Skins provide:
- Visible progress ("I earned this")
- Non-paying rewards for free users
- Encouragement for streaks, exploration, completion
- Shareable achievements: "I just unlocked Gothic theme"

## Default Skin: "Midnight"

The default theme (Figma design):
- Deep purple-black backgrounds
- Teal/cyan accents
- Lavender play button

See [visual-system.md](./visual-system.md) for complete color specifications.

## Unlockable Skins

| Skin | Unlock Condition | Vibe |
|------|------------------|------|
| **Midnight** | Default | Dark purple, teal accents |
| **Asteroids** | Finish 3 books | Retro arcade - true black, neon green |
| **Parchment** | Finish 1 book | Warm cream, sepia, old paper feel |
| **Noir** | Listen for 10 hours | Pure black, white text, red accents |
| **Ocean** | 7-day streak | Deep blues, aqua highlights |
| **Forest** | Finish 5 books | Dark greens, gold accents |
| **Sunrise** | Early bird (listen before 7am, 5x) | Warm oranges, soft yellows |
| **Terminal** | Ask 50 questions | Full terminal mode (see below) |
| **Kindle** | Import 10 books | E-ink inspired, paper white, minimal |
| **Cosmos** | Finish a sci-fi book | Star field bg, purple nebula accents |
| **Gothic** | Finish a horror book | Deep burgundy, aged gold, dramatic |
| **Minimalist** | Listen at 2x speed for 5 hours | Pure white, black text, zero chrome |
| **Vintage** | Complete 25 hours | Muted browns, art deco touches |

## Terminal Skin (Special Edition)

Not just colors - a complete UI transformation. The app becomes a terminal interface.

**Unlock**: Ask 50 questions (power users only)

### Home Screen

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

### Player Screen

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

### Ask Interface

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

### Features Unique to Terminal Skin

- All text is monospace (SF Mono / Menlo)
- UI elements look like command output
- Blinking cursor on input fields
- "Scanning..." and "Loading..." animations
- Responses stream in character-by-character
- Chapter citations show as file paths (ch3.txt:142)

### Easter Egg Commands

Type actual commands that work:
- `ls` - list books
- `pwd` - show current book/chapter
- `grep "winston"` - search book
- `man multiverse` - show help
- `sudo rm -rf /` - "Nice try. Position saved."

### Keyboard Support

With external keyboard:
- Full keyboard navigation
- Tab between controls
- Type to search
- Vim-style hjkl navigation
- `/` to search
- `?` for quick "what happened?" ask

### Hint Toward CLI

- Footer occasionally shows: `brew install multiverse for the real thing`
- Typing `exit` shows: "Looking for the CLI? brew install multiverse"
- Creates curiosity, drives discovery of Terminal Edition

See [../future/terminal-edition.md](../future/terminal-edition.md) for the full CLI version.

## Genre-Matched Unlocks

Future enhancement - unlock themed skins by finishing specific genres:

- Finish a mystery → unlock "Detective" skin (dark with magnifying glass motifs)
- Finish philosophy → unlock "Stoic" skin (marble textures, classical)
- Finish romance → unlock "Blush" skin (soft pinks, warm)

## Seasonal/Limited Skins

Create FOMO and return visits:

- **"Spooky"** - Available in October only
- **"Cozy"** - Winter holidays theme
- **"Fresh"** - Spring refresh

## Pro Exclusive Skins

2-3 premium skins only for Pro subscribers:

- **"Luxury"** - Rich blacks, gold foil accents
- **"Aurora"** - Animated northern lights background

Provides subtle flex and additional Pro value.

## Skin Data Model

```swift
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

## Unlock Experience

1. User hits milestone
2. Subtle celebration (confetti? gentle haptic?)
3. "New skin unlocked: Parchment" toast
4. Skin automatically previewed for 5 seconds
5. "Keep it" or "Maybe later" - no pressure
6. Can always change in Settings → Appearance

## Skin Preview (Settings)

- Settings shows all skins in a grid
- Locked skins are grayscale with lock icon
- Tap to see preview + unlock condition
- Progress indicator: "12 more hours to unlock Ocean"

## Engagement Psychology

Skins serve multiple purposes:

1. **Visible Progress**: "I earned this" feeling
2. **Non-Paying Rewards**: Free users get something to work toward
3. **Encourages Behavior**: Streaks, exploration, completion
4. **Social Sharing**: "I just unlocked Gothic theme"
5. **Personalization**: Make the app feel like yours

## Implementation Notes

### Skin Switching

- Instant preview in Settings
- Smooth transition animation
- Persists across app restarts
- Syncs across devices (user preference)

### Performance

- Skins are lightweight color/font overrides
- No heavy assets or downloads
- Instant switching with no lag

### Accessibility

All skins maintain:
- WCAG 2.1 AA contrast ratios
- VoiceOver support
- Dynamic Type scaling

## Related Documentation

- [Visual Design System](./visual-system.md) - Base color palette and typography
- [Screen Specifications](./screens.md) - How skins apply to each screen
- [Terminal Edition](../future/terminal-edition.md) - Full CLI version
