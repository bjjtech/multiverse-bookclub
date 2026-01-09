//
//  Typography.swift
//  MultiverseBookClub
//
//  Design System - Typography Scale
//  SF Pro Hierarchy
//

import SwiftUI

extension Font {

    // MARK: - Display Text

    /// 48pt Bold - Hero text, large titles
    static let displayLarge = Font.system(size: 48, weight: .bold)

    /// 40pt Bold - Section headers
    static let displayMedium = Font.system(size: 40, weight: .bold)

    // MARK: - Titles

    /// 34pt Bold - Screen titles ("Home.", "My Books.")
    static let titleLarge = Font.system(size: 34, weight: .bold)

    /// 28pt Semibold - Card titles
    static let titleMedium = Font.system(size: 28, weight: .semibold)

    /// 22pt Semibold - Section headers
    static let titleSmall = Font.system(size: 22, weight: .semibold)

    // MARK: - Headlines

    /// 17pt Semibold - Emphasized body text
    static let headlinePrimary = Font.system(size: 17, weight: .semibold)

    /// 15pt Semibold - Secondary headlines
    static let headlineSecondary = Font.system(size: 15, weight: .semibold)

    // MARK: - Body Text

    /// 17pt Regular - Primary body text
    static let bodyLarge = Font.system(size: 17, weight: .regular)

    /// 15pt Regular - Secondary body text
    static let bodyMedium = Font.system(size: 15, weight: .regular)

    /// 13pt Regular - Tertiary body text
    static let bodySmall = Font.system(size: 13, weight: .regular)

    // MARK: - Captions

    /// 12pt Regular - Small labels, timestamps
    static let caption = Font.system(size: 12, weight: .regular)

    /// 11pt Regular - Tiny text, footnotes
    static let captionSmall = Font.system(size: 11, weight: .regular)

    // MARK: - Buttons

    /// 17pt Semibold - Primary buttons
    static let buttonLarge = Font.system(size: 17, weight: .semibold)

    /// 15pt Semibold - Secondary buttons
    static let buttonMedium = Font.system(size: 15, weight: .semibold)

    /// 13pt Semibold - Small buttons
    static let buttonSmall = Font.system(size: 13, weight: .semibold)
}

// MARK: - Text Styles (SwiftUI Extensions)

extension Text {

    /// Apply screen title style with optional teal dot
    func screenTitle(withDot: Bool = true) -> some View {
        HStack(spacing: 4) {
            self
                .font(.titleLarge)
                .foregroundColor(.textPrimary)
            if withDot {
                TealDot()
            }
        }
    }

    /// Apply uppercase section label style
    func sectionLabel() -> some View {
        self
            .font(.captionSmall)
            .foregroundColor(.textSecondary)
            .textCase(.uppercase)
            .tracking(1.2) // Letter spacing
    }

    /// Apply timestamp style
    func timestamp() -> some View {
        self
            .font(.caption)
            .foregroundColor(.textTertiary)
    }

    /// Apply book title style
    func bookTitle() -> some View {
        self
            .font(.headlinePrimary)
            .foregroundColor(.textPrimary)
            .lineLimit(2)
    }

    /// Apply book author style
    func bookAuthor() -> some View {
        self
            .font(.bodySmall)
            .foregroundColor(.textSecondary)
            .lineLimit(1)
    }
}

// MARK: - Preview

#Preview("Typography Scale") {
    ScrollView {
        VStack(alignment: .leading, spacing: 32) {

            TypographySection(title: "Display") {
                Text("Hero Text")
                    .font(.displayLarge)
                    .foregroundColor(.textPrimary)

                Text("Section Headers")
                    .font(.displayMedium)
                    .foregroundColor(.textPrimary)
            }

            TypographySection(title: "Titles") {
                Text("Screen Title")
                    .font(.titleLarge)
                    .foregroundColor(.textPrimary)

                Text("Card Title")
                    .font(.titleMedium)
                    .foregroundColor(.textPrimary)

                Text("Section Header")
                    .font(.titleSmall)
                    .foregroundColor(.textPrimary)
            }

            TypographySection(title: "Headlines") {
                Text("Primary Headline")
                    .font(.headlinePrimary)
                    .foregroundColor(.textPrimary)

                Text("Secondary Headline")
                    .font(.headlineSecondary)
                    .foregroundColor(.textPrimary)
            }

            TypographySection(title: "Body Text") {
                Text("Large body text for main content")
                    .font(.bodyLarge)
                    .foregroundColor(.textPrimary)

                Text("Medium body text for secondary content")
                    .font(.bodyMedium)
                    .foregroundColor(.textSecondary)

                Text("Small body text for tertiary content")
                    .font(.bodySmall)
                    .foregroundColor(.textTertiary)
            }

            TypographySection(title: "Captions") {
                Text("Caption for labels and timestamps")
                    .font(.caption)
                    .foregroundColor(.textTertiary)

                Text("Small caption for footnotes")
                    .font(.captionSmall)
                    .foregroundColor(.textTertiary)
            }

            TypographySection(title: "Buttons") {
                Text("Large Button")
                    .font(.buttonLarge)
                    .foregroundColor(.textPrimary)

                Text("Medium Button")
                    .font(.buttonMedium)
                    .foregroundColor(.textPrimary)

                Text("Small Button")
                    .font(.buttonSmall)
                    .foregroundColor(.textPrimary)
            }

            Divider()
                .background(Color.divider)

            TypographySection(title: "Styled Components") {
                Text("Home.")
                    .screenTitle(withDot: true)

                Text("CONTINUE READING")
                    .sectionLabel()

                Text("3:42")
                    .timestamp()

                VStack(alignment: .leading, spacing: 4) {
                    Text("1984")
                        .bookTitle()
                    Text("George Orwell")
                        .bookAuthor()
                }
            }
        }
        .padding()
    }
    .background(Color.backgroundPrimary)
}

// MARK: - Preview Helpers

struct TypographySection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.caption)
                .foregroundColor(.textSecondary)
                .textCase(.uppercase)
                .tracking(1.2)

            VStack(alignment: .leading, spacing: 8) {
                content
            }
        }
        .padding()
        .background(Color.backgroundSecondary)
        .cornerRadius(12)
    }
}
