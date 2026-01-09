//
//  Cards.swift
//  MultiverseBookClub
//
//  Design System - Card Components
//  Book cards, content cards, and response cards
//

import SwiftUI

// MARK: - Base Card

struct Card<Content: View>: View {
    let cornerRadius: CGFloat
    let backgroundColor: Color
    let shadowEnabled: Bool
    @ViewBuilder let content: Content

    init(
        cornerRadius: CGFloat = 16, // Per spec: 16pt on cards
        backgroundColor: Color = .backgroundElevated,
        shadowEnabled: Bool = false,
        @ViewBuilder content: () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.backgroundColor = backgroundColor
        self.shadowEnabled = shadowEnabled
        self.content = content()
    }

    var body: some View {
        content
            .background(backgroundColor)
            .cornerRadius(cornerRadius)
            .shadow(color: shadowEnabled ? .shadow : .clear, radius: 8, x: 0, y: 4)
    }
}

// MARK: - Book Card

struct BookCard: View {
    let title: String
    let author: String
    let coverImage: String? // Asset name or URL
    let progress: Double? // 0.0 to 1.0, nil if not started

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Cover Art
            ZStack {
                if let coverImage = coverImage {
                    // In real app, would load image from asset or URL
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [Color.accentMuted, Color.backgroundElevated],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .aspectRatio(0.67, contentMode: .fit) // Book cover ratio
                } else {
                    // Placeholder
                    Rectangle()
                        .fill(Color.backgroundSecondary)
                        .aspectRatio(0.67, contentMode: .fit)
                        .overlay(
                            Image(systemName: "book.fill")
                                .font(.system(size: 40))
                                .foregroundColor(.accentMuted)
                        )
                }

                // Progress Ring Overlay
                if let progress = progress, progress > 0 {
                    GeometryReader { geometry in
                        ProgressRing(
                            progress: progress,
                            lineWidth: 4,
                            color: .accentPrimary
                        )
                        .frame(width: geometry.size.width, height: geometry.size.width * 0.67)
                    }
                }
            }
            .cornerRadius(12)

            // Title and Author
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .bookTitle()

                Text(author)
                    .bookAuthor()
            }
        }
    }
}

// MARK: - Response Card (for Ask feature)

struct ResponseCard: View {
    let response: String
    let citations: [Citation]

    struct Citation: Identifiable {
        let id = UUID()
        let quote: String
        let chapter: String
        let timestamp: String
    }

    var body: some View {
        Card(backgroundColor: .backgroundSecondary) {
            VStack(alignment: .leading, spacing: 16) {
                // AI Response
                Text(response)
                    .font(.bodyLarge)
                    .foregroundColor(.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                // Citations
                if !citations.isEmpty {
                    Divider()
                        .background(Color.divider)

                    ForEach(citations) { citation in
                        CitationView(citation: citation)
                    }
                }
            }
            .padding(16)
        }
    }
}

struct CitationView: View {
    let citation: ResponseCard.Citation

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Quoted text
            Text(citation.quote)
                .font(.bodyMedium)
                .foregroundColor(.textSecondary)
                .italic()
                .padding(12)
                .background(Color.backgroundPrimary.opacity(0.5))
                .cornerRadius(8)

            // Citation info
            HStack {
                Image(systemName: "book.closed.fill")
                    .font(.caption)
                    .foregroundColor(.accentPrimary)

                Text("\(citation.chapter) · \(citation.timestamp)")
                    .font(.caption)
                    .foregroundColor(.accentPrimary)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.accentPrimary)
            }
        }
    }
}

// MARK: - Mini Player Card

struct MiniPlayerCard: View {
    let bookTitle: String
    let timeRemaining: String
    let coverImage: String?
    let isPlaying: Bool
    var onPlayPause: () -> Void
    var onSkip: () -> Void
    var onAsk: () -> Void
    var onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // Cover Thumbnail
                ZStack {
                    if let coverImage = coverImage {
                        Rectangle()
                            .fill(Color.backgroundSecondary)
                            .frame(width: 48, height: 48)
                    } else {
                        Rectangle()
                            .fill(Color.backgroundSecondary)
                            .frame(width: 48, height: 48)
                            .overlay(
                                Image(systemName: "book.fill")
                                    .font(.system(size: 20))
                                    .foregroundColor(.accentMuted)
                            )
                    }
                }
                .cornerRadius(8)

                // Title and Time
                VStack(alignment: .leading, spacing: 4) {
                    Text(bookTitle)
                        .font(.bodyMedium)
                        .foregroundColor(.textPrimary)
                        .lineLimit(1)

                    Text(timeRemaining)
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }

                Spacer()

                // Controls
                HStack(spacing: 8) {
                    Button(action: onSkip) {
                        Image(systemName: "goforward.30")
                            .font(.system(size: 18))
                            .foregroundColor(.textPrimary)
                    }

                    Button(action: onPlayPause) {
                        Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 16))
                            .foregroundColor(.backgroundPrimary)
                            .frame(width: 36, height: 36)
                            .background(Circle().fill(Color.accentSecondary))
                    }

                    Button(action: onAsk) {
                        Image(systemName: "mic.fill")
                            .font(.system(size: 16))
                            .foregroundColor(.backgroundPrimary)
                            .frame(width: 36, height: 36)
                            .background(Circle().fill(Color.accentPrimary))
                    }
                }
            }
            .padding(12)
        }
        .buttonStyle(PlainButtonStyle())
        .background(
            Color.backgroundElevated
                .opacity(0.95) // Glassmorphism effect
        )
        .cornerRadius(16)
        .shadow(color: .shadow, radius: 12, x: 0, y: -4)
    }
}

// MARK: - Info Card

struct InfoCard: View {
    let icon: String
    let title: String
    let description: String
    var accentColor: Color = .accentPrimary

    var body: some View {
        Card {
            HStack(spacing: 16) {
                // Icon
                Image(systemName: icon)
                    .font(.system(size: 28))
                    .foregroundColor(accentColor)
                    .frame(width: 56, height: 56)
                    .background(accentColor.opacity(0.15))
                    .cornerRadius(12)

                // Content
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headlinePrimary)
                        .foregroundColor(.textPrimary)

                    Text(description)
                        .font(.bodySmall)
                        .foregroundColor(.textSecondary)
                }

                Spacer()

                // Chevron
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.textTertiary)
            }
            .padding(16)
        }
    }
}

// MARK: - Empty State Card

struct EmptyStateCard: View {
    let icon: String
    let title: String
    let message: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: icon)
                .font(.system(size: 60))
                .foregroundColor(.accentMuted)

            VStack(spacing: 8) {
                Text(title)
                    .font(.titleMedium)
                    .foregroundColor(.textPrimary)

                Text(message)
                    .font(.bodyMedium)
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
            }

            if let actionTitle = actionTitle, let action = action {
                Button(actionTitle, action: action)
                    .primaryStyle()
            }
        }
        .padding(32)
        .frame(maxWidth: .infinity)
        .background(Color.backgroundSecondary)
        .cornerRadius(16)
    }
}

// MARK: - Preview

#Preview("Cards") {
    ScrollView {
        VStack(spacing: 24) {

            // Book Cards
            Text("BOOK CARDS")
                .sectionLabel()

            HStack(spacing: 16) {
                BookCard(
                    title: "1984",
                    author: "George Orwell",
                    coverImage: nil,
                    progress: 0.65
                )

                BookCard(
                    title: "Neuromancer",
                    author: "William Gibson",
                    coverImage: nil,
                    progress: nil
                )
            }

            Divider()
                .background(Color.divider)

            // Response Card
            Text("RESPONSE CARD")
                .sectionLabel()

            ResponseCard(
                response: "The Sprawl refers to the Boston-Atlanta Metropolitan Axis (BAMA), a massive urban sprawl on the east coast. It's where Case lived before being exiled to Chiba City.",
                citations: [
                    ResponseCard.Citation(
                        quote: "Home was BAMA, the Sprawl, the Boston-Atlanta Metropolitan Axis...",
                        chapter: "Chapter 1",
                        timestamp: "3:42"
                    )
                ]
            )

            Divider()
                .background(Color.divider)

            // Mini Player Card
            Text("MINI PLAYER")
                .sectionLabel()

            MiniPlayerCard(
                bookTitle: "1984",
                timeRemaining: "27h 46m left",
                coverImage: nil,
                isPlaying: true,
                onPlayPause: {},
                onSkip: {},
                onAsk: {},
                onTap: {}
            )

            Divider()
                .background(Color.divider)

            // Info Card
            Text("INFO CARDS")
                .sectionLabel()

            InfoCard(
                icon: "sparkles",
                title: "Ask the Book",
                description: "Get answers from what you've listened to"
            )

            InfoCard(
                icon: "moon.stars.fill",
                title: "Sleep Timer",
                description: "Fall asleep to your favorite books",
                accentColor: .accentSecondary
            )

            Divider()
                .background(Color.divider)

            // Empty State
            Text("EMPTY STATE")
                .sectionLabel()

            EmptyStateCard(
                icon: "book.closed.fill",
                title: "No Books Yet",
                message: "Import an EPUB to start listening, or explore our curated collection.",
                actionTitle: "Import Book",
                action: {}
            )
        }
        .padding()
    }
    .background(Color.backgroundPrimary)
}
