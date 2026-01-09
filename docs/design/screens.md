# Screen Specifications

Detailed specifications for each major screen in Multiverse Book Club.

## 1. Home Screen

### Layout

- **Status bar**: System-managed
- **Header**: "Home." (34pt bold) + teal dot + avatar (top right)
- **Content**: Scrollable vertical list of horizontal book carousels

### Sections

Each section has:
- Uppercase label (e.g., "DARK & HUMAN") in 13pt semibold
- Horizontal scroll of book covers
- Book covers: ~120pt width, natural aspect ratio
- 3-4 visible per row with peek of next book

### Mini Player Bar

Appears when a book is in progress:

- **Position**: Fixed bottom, above tab bar
- **Components**:
  - Book cover thumbnail (48pt)
  - Title + time remaining ("1984" / "27h 46m left")
  - Skip 30s button (circular, outlined)
  - Play button (circular, filled lavender)
  - Ask button (mic icon, teal circle)

### Tab Bar

4 tabs with icons and labels:
- Home
- My Books
- Discover
- Profile

**States**:
- Active: teal icon + text
- Inactive: muted purple

## 2. My Books Screen

### Layout

- **Header**: "My Books." + teal dot
- **Add button**: Teal circle with "+" (top right)
- **Content**: Grid of uploaded books (2 columns)

### Empty State Book Card

Used when EPUB lacks cover or metadata:
- Placeholder with book icon
- "My Uploaded Book" / "Unknown Author"
- Soft gradient background

### Book Card States

- **Default**: Cover image, title, author below
- **In Progress**: Progress ring overlay on cover
- **Processing**: Shimmer/loading state

### Mini Player

Same persistent bar as Home screen

## 3. Player Screen

### Layout (Full Screen)

- **Collapsed navigation**: Chevron (top left)
- **Background**: Gradient (purple tones matching cover)
- **Cover art**: Centered, ~280pt
- **Chapter title**: "Chapter 1 - Introduction"
- **Progress text**: "46% read in this book"
- **Scrubber bar**: With timestamps (28:45 / -07:55)
- **Playback controls**: Row of buttons

### Playback Controls

From left to right:
- Speed button (circular): "1x", "1.5x", etc.
- Chapter list (hamburger/list icon)
- Skip back 15s
- **Play/Pause** (large, centered, lavender fill)
- Skip forward 30s
- Sleep timer (moon icon)
- **Ask button** (mic icon, teal) - prominent!

### Scrubber

- Full width
- Teal fill for played portion
- Dot indicator at current position
- Time labels:
  - Left: elapsed time
  - Right: remaining time with minus sign (e.g., "-07:55")

## 4. Ask Sheet (Bottom Sheet Modal)

### Trigger

Tap mic button from player or mini player

### Layout

- **Drag handle**: Top center
- **Close button**: X (top right)
- **Background**: Blurred cover image (top portion)
- **Title**: "Ask" centered
- **Subtitle**: "Ask about what you've listened to"

### Scope Tabs

Pill-style segmented control with options:
- "Recent" (default - avoids spoilers)
- "Chapter"
- "Listened"

### Predictive Quick Prompts

Context-aware suggested questions based on:

1. **Real-time Analysis**
   - Analyzes last 2-3 paragraphs when Ask button tapped
   - Generates 3-5 probable questions for this exact moment
   - Considers: character introductions, plot twists, complex concepts, ambiguous events

2. **Crowdsourced Insights**
   - Shows popular questions from other readers at same position
   - Format: "12 people asked..."
   - Clustered by intent to avoid duplicates

3. **User History**
   - Remembers types of questions you typically ask
   - Prioritizes accordingly (character vs. plot questions)

### Question Input

- Text field for custom questions
- Pre-populated prompts as tappable pills
- Submit button or return key to send

### Response Display

- Answer text with citations
- Inline chapter references: "In Chapter 3, when..."
- Option to jump to cited passages
- Option to read passage aloud

## 5. Library View

### Grid/List View

- **Sort options**: Recently opened, title, author, date added
- **Search**: By title/author
- **Progress indicators**: On each book cover

### Book Card

- Cover image
- Title (16pt medium)
- Author
- Progress bar (if started)
- Last opened timestamp

## 6. Book Detail View

### Components

- Large cover art
- Title (bold, large)
- Author
- Description (from EPUB metadata)
- Reading progress (% and time remaining)
- Chapter list with individual progress
- "Continue Listening" prominent button
- Access to "Ask the Book" feature

### Chapter List

- Expandable list
- Chapter titles
- Progress indicators
- Tap to jump (position saved before jump)

## 7. In-Player Navigation

### Chapter List Overlay

- Drag-up sheet or modal
- Chapter list with progress
- Tap chapter to jump
- Current chapter highlighted
- "Return to bookmark" after jumping around

### Scrubber Details

- Chapter boundaries marked on timeline
- Drag to scrub
- Tap to jump to position
- Visual feedback during scrubbing

## Design Patterns

### Common Elements

All screens share:
- Teal dot after main titles
- Consistent typography hierarchy
- Dark purple backgrounds
- Teal/lavender accents
- Rounded corners (16pt cards, 24pt buttons)

### Transitions

- Smooth animations between screens
- Respect Reduce Motion setting
- Book cover expands from thumbnail to full player
- Bottom sheets slide up with spring animation

### Touch Targets

- Minimum 44pt touch targets for all interactive elements
- Generous padding around buttons
- Clear visual feedback on tap

## Related Documentation

- [Visual Design System](./visual-system.md) - Colors, typography, and brand elements
- [Themes & Skins](./themes-skins.md) - Alternative visual themes
- [iOS Architecture](../technical/ios-architecture.md) - Implementation structure
