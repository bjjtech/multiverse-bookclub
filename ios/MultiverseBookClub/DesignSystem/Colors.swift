//
//  Colors.swift
//  MultiverseBookClub
//
//  Design System - Color Palette
//  Midnight Theme (Default)
//

import SwiftUI

extension Color {

    // MARK: - Background Colors

    /// Deep purple-black - Main background
    static let backgroundPrimary = Color(hex: "#1A1625")

    /// Slightly lighter - Cards, sections
    static let backgroundSecondary = Color(hex: "#252033")

    /// Card backgrounds, input fields
    static let backgroundElevated = Color(hex: "#2D2640")

    // MARK: - Accent Colors

    /// Teal/cyan - CTAs, active states
    static let accentPrimary = Color(hex: "#00D9C4")

    /// Soft lavender - Play button, highlights
    static let accentSecondary = Color(hex: "#E8D4F8")

    /// Muted purple - Inactive icons
    static let accentMuted = Color(hex: "#6B5B7A")

    // MARK: - Text Colors

    /// White - Primary text
    static let textPrimary = Color(hex: "#FFFFFF")

    /// Light gray - Secondary text
    static let textSecondary = Color(hex: "#C8BEDB")

    /// Muted - Tertiary text
    static let textTertiary = Color(hex: "#8A7DA0")

    // MARK: - UI Element Colors

    /// Subtle separators
    static let divider = Color(hex: "#3D3352")

    /// Progress bars
    static let progress = Color(hex: "#00D9C4")

    /// Shadow overlay
    static let shadow = Color.black.opacity(0.3)

    // MARK: - Helper Initializer

    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Teal Dot Brand Element

struct TealDot: View {
    var size: CGFloat = 8

    var body: some View {
        Circle()
            .fill(Color.accentPrimary)
            .frame(width: size, height: size)
    }
}

// MARK: - Preview

#Preview("Color Palette") {
    ScrollView {
        VStack(alignment: .leading, spacing: 24) {

            ColorSection(title: "Background Colors") {
                ColorSwatch(name: "Primary", color: .backgroundPrimary)
                ColorSwatch(name: "Secondary", color: .backgroundSecondary)
                ColorSwatch(name: "Elevated", color: .backgroundElevated)
            }

            ColorSection(title: "Accent Colors") {
                ColorSwatch(name: "Primary (Teal)", color: .accentPrimary)
                ColorSwatch(name: "Secondary (Lavender)", color: .accentSecondary)
                ColorSwatch(name: "Muted", color: .accentMuted)
            }

            ColorSection(title: "Text Colors") {
                ColorSwatch(name: "Primary", color: .textPrimary)
                ColorSwatch(name: "Secondary", color: .textSecondary)
                ColorSwatch(name: "Tertiary", color: .textTertiary)
            }

            ColorSection(title: "UI Elements") {
                ColorSwatch(name: "Divider", color: .divider)
                ColorSwatch(name: "Progress", color: .progress)
            }

            ColorSection(title: "Brand Element") {
                HStack(spacing: 12) {
                    Text("Teal Dot")
                        .foregroundColor(.textPrimary)
                    TealDot()
                    TealDot(size: 12)
                    TealDot(size: 16)
                }
                .padding()
                .background(Color.backgroundSecondary)
                .cornerRadius(12)
            }
        }
        .padding()
    }
    .background(Color.backgroundPrimary)
}

// MARK: - Preview Helpers

struct ColorSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .foregroundColor(.textSecondary)
            content
        }
    }
}

struct ColorSwatch: View {
    let name: String
    let color: Color

    var body: some View {
        HStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(color)
                .frame(width: 60, height: 40)
            Text(name)
                .foregroundColor(.textPrimary)
            Spacer()
        }
        .padding(12)
        .background(Color.backgroundSecondary)
        .cornerRadius(12)
    }
}
