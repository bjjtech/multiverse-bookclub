# Visual Design System

This document defines the core visual design system for Multiverse Book Club, based on the Figma designs. The default theme features a dark aesthetic with purple/lavender accents.

## Color Palette

### Background Colors

```
primary:    #1A1625    // Deep purple-black (main bg)
secondary:  #252033    // Slightly lighter (cards, sections)
elevated:   #2D2640    // Card backgrounds, input fields
```

### Accent Colors

```
primary:    #00D9C4    // Teal/cyan (CTAs, active states)
secondary:  #E8D4F8    // Soft lavender (play button, highlights)
muted:      #6B5B7A    // Muted purple (inactive icons)
```

### Text Colors

```
primary:    #FFFFFF    // Main text
secondary:  #A89BB5    // Subtitles, metadata
accent:     #00D9C4    // Links, active labels
```

### UI Element Colors

```
divider:    #3D3352    // Subtle separators
progress:   #00D9C4    // Progress bars
shadow:     rgba(0,0,0,0.3)
```

## Typography

### Font Family

- **Primary**: SF Pro (iOS system font)

### Type Hierarchy

```
screenTitle:   34pt, Bold      // "Home.", "My Books."
sectionTitle:  13pt, Semibold  // "DARK & HUMAN", uppercase, letter-spacing
bookTitle:     16pt, Medium    // Book titles in grid
bodyText:      15pt, Regular   // Descriptions, content
caption:       13pt, Regular   // Metadata, timestamps
miniPlayer:    15pt, Semibold  // Now playing title
```

## Signature Elements

### Brand Marks

- **Teal dot after titles**: "Home." "My Books." - playful brand mark that distinguishes the app

### Layout Patterns

- **Horizontal scroll sections**: Curated collections on Home screen
- **Rounded corners**: 16pt on cards, 24pt on buttons
- **Glassmorphism**: Mini player bar has subtle blur/transparency effect

### Visual Language

The design emphasizes:
- Dark, immersive aesthetic for reading/listening
- High contrast for readability
- Minimal chrome to focus on content
- Playful touches (teal dots) without being overly cute
- Professional polish that feels premium

## App Skins Overview

Users can unlock alternative visual themes as they engage with the app. See [themes-skins.md](./themes-skins.md) for complete details.

### Default Skin: "Midnight"

The default theme (shown in Figma designs):
- Deep purple-black backgrounds
- Teal/cyan accents
- Lavender play button

### Example Alternative: Asteroids Theme

Retro arcade aesthetic unlocked by finishing 3 books:

```
Background:
  primary:    #0A0A0A    // True black
  secondary:  #111111    // Slightly lifted black
  elevated:   #1A1A1A    // Card backgrounds

Accent:
  primary:    #39FF14    // Neon green (arcade phosphor)
  secondary:  #39FF14    // Same green for consistency
  muted:      #1B5E20    // Darker green for inactive

Text:
  primary:    #FFFFFF    // White
  secondary:  #7CB342    // Muted green
  accent:     #39FF14    // Bright green links

UI:
  progress:   #39FF14    // Green scrubber
  icons:      #39FF14    // All icons in neon green
  dividers:   #222222    // Subtle dark lines
```

**Vibe**: Classic arcade cabinet, Atari, old-school terminal. The green-on-black is high contrast and easy on eyes in the dark. Appeals to retro gaming fans and developers.

## Accessibility Considerations

### Color Contrast

All color combinations meet WCAG 2.1 AA standards:
- Normal text: 4.5:1 minimum
- Large text: 3:1 minimum

### Dynamic Type

All text scales with system accessibility settings (AX1-AX7).

### Reduce Motion

Respects `UIAccessibility.isReduceMotionEnabled` for animations.

## Related Documentation

- [Themes & Skins System](./themes-skins.md) - Complete unlockable theme system
- [Screen Specifications](./screens.md) - How design system applies to screens
- [iOS Architecture](../technical/ios-architecture.md) - Implementation details
