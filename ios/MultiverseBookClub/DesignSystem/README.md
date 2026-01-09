# Multiverse Book Club - Design System

> **Foundation Layer for A3: Design System Foundation**

A complete SwiftUI design system implementing the Midnight theme from the OPENSPEC.

## 📦 What's Included

### 1. Colors.swift
Complete color palette with semantic naming:
- **Background Colors**: `backgroundPrimary`, `backgroundSecondary`, `backgroundElevated`
- **Accent Colors**: `accentPrimary` (teal), `accentSecondary` (lavender), `accentMuted`
- **Text Colors**: `textPrimary`, `textSecondary`, `textTertiary`
- **UI Elements**: `divider`, `progress`, `shadow`
- **TealDot Component**: The signature brand element

```swift
// Usage Examples
Text("Hello").foregroundColor(.textPrimary)
Rectangle().fill(Color.accentPrimary)
TealDot(size: 12)
```

### 2. Typography.swift
SF Pro hierarchy with semantic styles:
- **Display**: 48pt, 40pt
- **Titles**: 34pt, 28pt, 22pt
- **Headlines**: 17pt, 15pt
- **Body**: 17pt, 15pt, 13pt
- **Captions**: 12pt, 11pt
- **Buttons**: 17pt, 15pt, 13pt

**Convenience Extensions**:
```swift
Text("Home.").screenTitle(withDot: true)
Text("CONTINUE READING").sectionLabel()
Text("3:42").timestamp()
Text("1984").bookTitle()
Text("George Orwell").bookAuthor()
```

### 3. Buttons.swift
Five button styles with variants:

**Button Styles**:
- `PrimaryButtonStyle` - Teal fill
- `SecondaryButtonStyle` - Lavender fill
- `OutlinedButtonStyle` - Stroke only
- `TextButtonStyle` - No background
- `CircularIconButtonStyle` - Icon buttons

**Convenience Extensions**:
```swift
Button("Continue") { }.primaryStyle(size: .large, fullWidth: true)
Button("Cancel") { }.outlinedStyle(color: .textSecondary)
Button("View All") { }.textStyle()
```

**Specialized Components**:
- `PlayButton` - Large play/pause (lavender, 60pt)
- `SkipButton` - Skip backward/forward (15s/30s)
- `SpeedButton` - Speed selector (1x, 1.5x, etc.)
- `AskButton` - Mic button (teal, 48pt)
- `AddButton` - Plus button (teal, 56pt)

### 4. Cards.swift
Reusable card components:

**Base Card**:
```swift
Card(cornerRadius: 16, backgroundColor: .backgroundElevated) {
    // Your content
}
```

**Specialized Cards**:
- `BookCard` - Cover, title, author, progress ring
- `ResponseCard` - AI responses with citations
- `MiniPlayerCard` - Persistent bottom player
- `InfoCard` - Icon + title + description
- `EmptyStateCard` - Empty state with action

**Usage Example**:
```swift
BookCard(
    title: "1984",
    author: "George Orwell",
    coverImage: nil,
    progress: 0.65
)

MiniPlayerCard(
    bookTitle: "1984",
    timeRemaining: "27h 46m left",
    isPlaying: true,
    onPlayPause: { },
    onSkip: { },
    onAsk: { },
    onTap: { }
)
```

### 5. ProgressViews.swift
Progress indicators and loading states:

**Components**:
- `ProgressBar` - Linear progress indicator
- `ProgressRing` - Circular progress (book covers)
- `AudioScrubber` - Seekable audio timeline
- `ChapterProgressIndicator` - Chapter + percentage
- `BookSpineProgressDots` - Spine-shaped chapter dots
- `LoadingIndicator` - Spinning loader
- `ShimmerView` - Loading skeleton animation
- `ProcessingIndicator` - Modal processing state

**Usage Example**:
```swift
ProgressBar(progress: 0.65, height: 4)

ProgressRing(
    progress: 0.65,
    lineWidth: 8,
    showPercentage: true
)

AudioScrubber(
    progress: $currentProgress,
    currentTime: "3:42",
    totalTime: "27:46",
    onSeek: { newProgress in
        // Handle seek
    }
)

BookSpineProgressDots(
    totalChapters: 24,
    completedChapters: 6,
    currentChapter: 7
)
```

## 🎨 Design Principles

### Midnight Theme (Default)
- **Deep purple-black backgrounds** (#1A1625)
- **Teal/cyan accents** (#00D9C4)
- **Lavender play button** (#E8D4F8)
- **16pt corner radius** on cards
- **24pt corner radius** on buttons
- **Glassmorphism** on mini player

### Signature Elements
1. **Teal dot** after titles ("Home." "My Books.")
2. **Rounded corners** everywhere
3. **Subtle shadows** for elevation
4. **Smooth animations** (0.1s ease-in-out, 0.3s spring)

## 📁 File Structure

```
MultiverseBookClub/
└── DesignSystem/
    ├── Colors.swift           # Color palette + TealDot
    ├── Typography.swift       # SF Pro hierarchy
    ├── Buttons.swift          # Button styles + components
    ├── Cards.swift            # Card components
    ├── ProgressViews.swift    # Progress indicators
    └── README.md              # This file
```

## 🚀 Integration with Xcode Project

Once the Xcode project is created (A1: iOS Project Scaffold), add these files:

1. **Drag and drop** all `.swift` files into Xcode
2. **Add to target**: MultiverseBookClub (iOS app target)
3. **Create group**: `DesignSystem` in the project navigator
4. **Build** to verify no errors

## 📱 SwiftUI Previews

Every file includes comprehensive SwiftUI previews:

```swift
#Preview("Color Palette") { ... }
#Preview("Typography Scale") { ... }
#Preview("Button Styles") { ... }
#Preview("Cards") { ... }
#Preview("Progress Views") { ... }
```

**To view previews in Xcode**:
1. Open any `.swift` file
2. Click the canvas button (⌥⌘↩)
3. Preview renders automatically

## 🎯 Roadmap Integration

**✅ A3: Design System Foundation** (COMPLETE)
- [x] Color palette (Midnight theme)
- [x] Typography scale (SF Pro hierarchy)
- [x] Button components
- [x] Card components
- [x] Progress bars/rings
- [x] Teal dot brand element

**Next Steps**:
- **A1**: Create Xcode project structure
- **A2**: Core Data models
- **A4**: EPUB parser
- Then integrate these components into actual screens (Group C)

## 💡 Usage Tips

### Consistency
Always use design system components instead of creating custom styles:
```swift
// ✅ Good
Button("Continue") { }.primaryStyle()

// ❌ Bad
Button("Continue") { }
    .padding()
    .background(Color(hex: "#00D9C4"))
    .cornerRadius(24)
```

### Composition
Combine components for complex UIs:
```swift
Card {
    VStack(spacing: 16) {
        Text("Book Title").bookTitle()
        ProgressBar(progress: 0.65)
        Button("Continue") { }.primaryStyle(fullWidth: true)
    }
    .padding()
}
```

### Extensibility
Add new components following existing patterns:
- Keep files focused (Colors, Typography, etc.)
- Include SwiftUI previews
- Document with code comments
- Use semantic naming

## 🎨 Future Skins

This design system implements **Midnight** (default). Future skins will override:
- Color palette
- Optional: font family, button style, icon set
- Same component structure

Planned skins:
- **Asteroids** (neon green, arcade)
- **Parchment** (sepia, old paper)
- **Noir** (black/white/red)
- **Terminal** (monospace, green on black)

## 📝 Notes

- All colors use hex initializer extension
- All fonts use SF Pro (system default)
- All animations use consistent timing
- All corner radii follow spec (16pt cards, 24pt buttons)
- Glassmorphism effect on mini player (opacity 0.95)

---

**Built with ❤️ for Multiverse Book Club**
*"The journey of a thousand audiobooks begins with a single play button."*
