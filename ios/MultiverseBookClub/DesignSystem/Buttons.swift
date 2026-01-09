//
//  Buttons.swift
//  MultiverseBookClub
//
//  Design System - Button Components
//  Various button styles following the Midnight theme
//

import SwiftUI

// MARK: - Button Styles

/// Primary action button - Teal/cyan fill
struct PrimaryButtonStyle: ButtonStyle {
    var size: ButtonSize = .large
    var isFullWidth: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(size.font)
            .foregroundColor(.textPrimary)
            .padding(.horizontal, size.horizontalPadding)
            .padding(.vertical, size.verticalPadding)
            .frame(maxWidth: isFullWidth ? .infinity : nil)
            .background(Color.accentPrimary)
            .cornerRadius(size.cornerRadius)
            .opacity(configuration.isPressed ? 0.8 : 1.0)
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

/// Secondary action button - Lavender fill
struct SecondaryButtonStyle: ButtonStyle {
    var size: ButtonSize = .large
    var isFullWidth: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(size.font)
            .foregroundColor(.backgroundPrimary)
            .padding(.horizontal, size.horizontalPadding)
            .padding(.vertical, size.verticalPadding)
            .frame(maxWidth: isFullWidth ? .infinity : nil)
            .background(Color.accentSecondary)
            .cornerRadius(size.cornerRadius)
            .opacity(configuration.isPressed ? 0.8 : 1.0)
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

/// Outlined button - Stroke only
struct OutlinedButtonStyle: ButtonStyle {
    var size: ButtonSize = .large
    var color: Color = .accentPrimary
    var isFullWidth: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(size.font)
            .foregroundColor(color)
            .padding(.horizontal, size.horizontalPadding)
            .padding(.vertical, size.verticalPadding)
            .frame(maxWidth: isFullWidth ? .infinity : nil)
            .background(
                RoundedRectangle(cornerRadius: size.cornerRadius)
                    .stroke(color, lineWidth: 2)
            )
            .opacity(configuration.isPressed ? 0.7 : 1.0)
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

/// Text button - No background
struct TextButtonStyle: ButtonStyle {
    var size: ButtonSize = .medium
    var color: Color = .accentPrimary

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(size.font)
            .foregroundColor(color)
            .opacity(configuration.isPressed ? 0.6 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

/// Circular icon button (for play, skip, etc.)
struct CircularIconButtonStyle: ButtonStyle {
    var size: CGFloat = 60
    var backgroundColor: Color = .accentSecondary
    var foregroundColor: Color = .backgroundPrimary

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: size * 0.4, weight: .semibold))
            .foregroundColor(foregroundColor)
            .frame(width: size, height: size)
            .background(
                Circle()
                    .fill(backgroundColor)
            )
            .opacity(configuration.isPressed ? 0.8 : 1.0)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// MARK: - Button Sizes

enum ButtonSize {
    case small
    case medium
    case large

    var font: Font {
        switch self {
        case .small: return .buttonSmall
        case .medium: return .buttonMedium
        case .large: return .buttonLarge
        }
    }

    var horizontalPadding: CGFloat {
        switch self {
        case .small: return 12
        case .medium: return 16
        case .large: return 24
        }
    }

    var verticalPadding: CGFloat {
        switch self {
        case .small: return 8
        case .medium: return 10
        case .large: return 12
        }
    }

    var cornerRadius: CGFloat {
        24 // Per spec: 24pt on buttons
    }
}

// MARK: - Button Extensions

extension Button {

    func primaryStyle(size: ButtonSize = .large, fullWidth: Bool = false) -> some View {
        self.buttonStyle(PrimaryButtonStyle(size: size, isFullWidth: fullWidth))
    }

    func secondaryStyle(size: ButtonSize = .large, fullWidth: Bool = false) -> some View {
        self.buttonStyle(SecondaryButtonStyle(size: size, isFullWidth: fullWidth))
    }

    func outlinedStyle(size: ButtonSize = .large, color: Color = .accentPrimary, fullWidth: Bool = false) -> some View {
        self.buttonStyle(OutlinedButtonStyle(size: size, color: color, isFullWidth: fullWidth))
    }

    func textStyle(size: ButtonSize = .medium, color: Color = .accentPrimary) -> some View {
        self.buttonStyle(TextButtonStyle(size: size, color: color))
    }

    func circularIcon(size: CGFloat = 60, background: Color = .accentSecondary, foreground: Color = .backgroundPrimary) -> some View {
        self.buttonStyle(CircularIconButtonStyle(size: size, backgroundColor: background, foregroundColor: foreground))
    }
}

// MARK: - Common Button Components

struct PlayButton: View {
    var isPlaying: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: isPlaying ? "pause.fill" : "play.fill")
        }
        .circularIcon(size: 60, background: .accentSecondary, foreground: .backgroundPrimary)
    }
}

struct SkipButton: View {
    enum Direction {
        case backward
        case forward
    }

    var direction: Direction
    var seconds: Int
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: direction == .backward ? "gobackward.\(seconds)" : "goforward.\(seconds)")
        }
        .circularIcon(size: 48, background: .clear, foreground: .textPrimary)
        .overlay(
            Circle()
                .stroke(Color.textSecondary.opacity(0.3), lineWidth: 1)
        )
    }
}

struct SpeedButton: View {
    var speed: Double
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(String(format: "%.1fx", speed))
                .font(.system(size: 14, weight: .semibold))
        }
        .circularIcon(size: 44, background: .backgroundElevated, foreground: .textPrimary)
    }
}

struct AskButton: View {
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "mic.fill")
        }
        .circularIcon(size: 48, background: .accentPrimary, foreground: .backgroundPrimary)
    }
}

struct AddButton: View {
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
        }
        .circularIcon(size: 56, background: .accentPrimary, foreground: .backgroundPrimary)
    }
}

// MARK: - Preview

#Preview("Button Styles") {
    ScrollView {
        VStack(alignment: .leading, spacing: 32) {

            // Primary Buttons
            ButtonSection(title: "Primary Buttons") {
                Button("Continue Listening") {}
                    .primaryStyle(size: .large, fullWidth: true)

                Button("Start Reading") {}
                    .primaryStyle(size: .medium)

                Button("Import") {}
                    .primaryStyle(size: .small)
            }

            // Secondary Buttons
            ButtonSection(title: "Secondary Buttons") {
                Button("Resume Playback") {}
                    .secondaryStyle(size: .large, fullWidth: true)

                Button("View Details") {}
                    .secondaryStyle(size: .medium)

                Button("Save") {}
                    .secondaryStyle(size: .small)
            }

            // Outlined Buttons
            ButtonSection(title: "Outlined Buttons") {
                Button("Learn More") {}
                    .outlinedStyle(size: .large, fullWidth: true)

                Button("Cancel") {}
                    .outlinedStyle(size: .medium, color: .textSecondary)

                Button("Skip") {}
                    .outlinedStyle(size: .small)
            }

            // Text Buttons
            ButtonSection(title: "Text Buttons") {
                Button("View All") {}
                    .textStyle()

                Button("Dismiss") {}
                    .textStyle(color: .textSecondary)
            }

            // Circular Icon Buttons
            ButtonSection(title: "Circular Icon Buttons") {
                HStack(spacing: 16) {
                    PlayButton(isPlaying: false) {}
                    PlayButton(isPlaying: true) {}
                }

                HStack(spacing: 16) {
                    SkipButton(direction: .backward, seconds: 15) {}
                    SkipButton(direction: .forward, seconds: 30) {}
                }

                HStack(spacing: 16) {
                    SpeedButton(speed: 1.0) {}
                    SpeedButton(speed: 1.5) {}
                    SpeedButton(speed: 2.0) {}
                }

                HStack(spacing: 16) {
                    AskButton {}
                    AddButton {}
                }
            }
        }
        .padding()
    }
    .background(Color.backgroundPrimary)
}

// MARK: - Preview Helpers

struct ButtonSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.caption)
                .foregroundColor(.textSecondary)
                .textCase(.uppercase)
                .tracking(1.2)

            VStack(alignment: .leading, spacing: 12) {
                content
            }
        }
        .padding()
        .background(Color.backgroundSecondary)
        .cornerRadius(16)
    }
}
