//
//  ProgressViews.swift
//  MultiverseBookClub
//
//  Design System - Progress Indicators
//  Progress bars, rings, and loading states
//

import SwiftUI

// MARK: - Linear Progress Bar

struct ProgressBar: View {
    let progress: Double // 0.0 to 1.0
    var height: CGFloat = 4
    var backgroundColor: Color = .backgroundSecondary
    var foregroundColor: Color = .progress
    var cornerRadius: CGFloat = 2

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Background
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(backgroundColor)

                // Progress
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(foregroundColor)
                    .frame(width: geometry.size.width * min(max(progress, 0), 1))
            }
        }
        .frame(height: height)
    }
}

// MARK: - Progress Ring

struct ProgressRing: View {
    let progress: Double // 0.0 to 1.0
    var lineWidth: CGFloat = 8
    var color: Color = .progress
    var backgroundColor: Color = .backgroundSecondary
    var showPercentage: Bool = false

    var body: some View {
        ZStack {
            // Background Circle
            Circle()
                .stroke(backgroundColor, lineWidth: lineWidth)

            // Progress Circle
            Circle()
                .trim(from: 0, to: min(max(progress, 0), 1))
                .stroke(
                    color,
                    style: StrokeStyle(
                        lineWidth: lineWidth,
                        lineCap: .round
                    )
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.3), value: progress)

            // Percentage Text
            if showPercentage {
                Text("\(Int(progress * 100))%")
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }
        }
    }
}

// MARK: - Audio Scrubber

struct AudioScrubber: View {
    @Binding var progress: Double // 0.0 to 1.0
    let currentTime: String
    let totalTime: String
    var onSeek: ((Double) -> Void)?

    @State private var isDragging = false
    @State private var dragProgress: Double = 0

    var body: some View {
        VStack(spacing: 8) {
            // Scrubber
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background Track
                    Capsule()
                        .fill(Color.backgroundSecondary)
                        .frame(height: 4)

                    // Progress Track
                    Capsule()
                        .fill(Color.progress)
                        .frame(width: geometry.size.width * (isDragging ? dragProgress : progress), height: 4)

                    // Thumb
                    Circle()
                        .fill(Color.accentPrimary)
                        .frame(width: 16, height: 16)
                        .offset(x: geometry.size.width * (isDragging ? dragProgress : progress) - 8)
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { value in
                                    isDragging = true
                                    let newProgress = min(max(value.location.x / geometry.size.width, 0), 1)
                                    dragProgress = newProgress
                                }
                                .onEnded { value in
                                    let newProgress = min(max(value.location.x / geometry.size.width, 0), 1)
                                    progress = newProgress
                                    isDragging = false
                                    onSeek?(newProgress)
                                }
                        )
                }
            }
            .frame(height: 16)

            // Time Labels
            HStack {
                Text(currentTime)
                    .font(.caption)
                    .foregroundColor(.textSecondary)

                Spacer()

                Text(totalTime)
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }
        }
    }
}

// MARK: - Chapter Progress Indicator

struct ChapterProgressIndicator: View {
    let currentChapter: Int
    let totalChapters: Int
    let progress: Double // Progress within current chapter

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Chapter Info
            HStack {
                Text("Chapter \(currentChapter) of \(totalChapters)")
                    .font(.caption)
                    .foregroundColor(.textSecondary)

                Spacer()

                Text("\(Int(progress * 100))%")
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }

            // Progress Bar
            ProgressBar(
                progress: progress,
                height: 6,
                foregroundColor: .accentSecondary
            )
        }
    }
}

// MARK: - Book Spine Progress Dots

struct BookSpineProgressDots: View {
    let totalChapters: Int
    let completedChapters: Int
    let currentChapter: Int
    let maxDotsToShow: Int = 20

    var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<min(totalChapters, maxDotsToShow), id: \.self) { index in
                let chapterNumber = index + 1
                let isCompleted = chapterNumber <= completedChapters
                let isCurrent = chapterNumber == currentChapter

                Capsule()
                    .fill(isCompleted ? Color.progress : Color.backgroundSecondary)
                    .frame(width: 3, height: isCurrent ? 16 : 12)
                    .opacity(isCurrent ? 1.0 : 0.7)
            }

            if totalChapters > maxDotsToShow {
                Text("+\(totalChapters - maxDotsToShow)")
                    .font(.system(size: 8))
                    .foregroundColor(.textTertiary)
            }
        }
    }
}

// MARK: - Loading Indicator

struct LoadingIndicator: View {
    var size: CGFloat = 40
    var color: Color = .accentPrimary

    @State private var isAnimating = false

    var body: some View {
        Circle()
            .trim(from: 0, to: 0.7)
            .stroke(color, style: StrokeStyle(lineWidth: 3, lineCap: .round))
            .frame(width: size, height: size)
            .rotationEffect(.degrees(isAnimating ? 360 : 0))
            .animation(
                .linear(duration: 1)
                    .repeatForever(autoreverses: false),
                value: isAnimating
            )
            .onAppear {
                isAnimating = true
            }
    }
}

// MARK: - Shimmer Loading Effect

struct ShimmerView: View {
    @State private var phase: CGFloat = 0

    var body: some View {
        LinearGradient(
            colors: [
                Color.backgroundSecondary,
                Color.backgroundElevated,
                Color.backgroundSecondary
            ],
            startPoint: .leading,
            endPoint: .trailing
        )
        .mask(
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [.clear, .white, .clear],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .offset(x: phase)
        )
        .onAppear {
            withAnimation(
                .linear(duration: 1.5)
                    .repeatForever(autoreverses: false)
            ) {
                phase = 400
            }
        }
    }
}

struct ShimmerBookCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Cover placeholder
            Rectangle()
                .fill(Color.backgroundSecondary)
                .aspectRatio(0.67, contentMode: .fit)
                .cornerRadius(12)
                .overlay(ShimmerView())

            // Title placeholder
            Rectangle()
                .fill(Color.backgroundSecondary)
                .frame(height: 16)
                .cornerRadius(4)
                .overlay(ShimmerView())

            // Author placeholder
            Rectangle()
                .fill(Color.backgroundSecondary)
                .frame(height: 12)
                .frame(width: 100)
                .cornerRadius(4)
                .overlay(ShimmerView())
        }
    }
}

// MARK: - Processing Indicator

struct ProcessingIndicator: View {
    let message: String
    var progress: Double? // nil for indeterminate

    var body: some View {
        VStack(spacing: 16) {
            if let progress = progress {
                // Determinate progress
                VStack(spacing: 12) {
                    ProgressRing(
                        progress: progress,
                        lineWidth: 6,
                        showPercentage: true
                    )
                    .frame(width: 80, height: 80)

                    Text(message)
                        .font(.bodyMedium)
                        .foregroundColor(.textSecondary)
                }
            } else {
                // Indeterminate progress
                VStack(spacing: 16) {
                    LoadingIndicator(size: 40)

                    Text(message)
                        .font(.bodyMedium)
                        .foregroundColor(.textSecondary)
                }
            }
        }
        .padding(32)
        .background(Color.backgroundElevated)
        .cornerRadius(16)
    }
}

// MARK: - Preview

#Preview("Progress Views") {
    ScrollView {
        VStack(spacing: 32) {

            // Progress Bars
            VStack(alignment: .leading, spacing: 16) {
                Text("PROGRESS BARS")
                    .sectionLabel()

                ProgressBar(progress: 0.25)
                ProgressBar(progress: 0.5)
                ProgressBar(progress: 0.75, height: 8)
                ProgressBar(progress: 1.0, height: 6, foregroundColor: .accentSecondary)
            }

            Divider()
                .background(Color.divider)

            // Progress Rings
            VStack(alignment: .leading, spacing: 16) {
                Text("PROGRESS RINGS")
                    .sectionLabel()

                HStack(spacing: 20) {
                    ProgressRing(progress: 0.25, lineWidth: 6)
                        .frame(width: 60, height: 60)

                    ProgressRing(progress: 0.5, lineWidth: 8)
                        .frame(width: 80, height: 80)

                    ProgressRing(progress: 0.75, lineWidth: 6, showPercentage: true)
                        .frame(width: 60, height: 60)
                }
            }

            Divider()
                .background(Color.divider)

            // Audio Scrubber
            VStack(alignment: .leading, spacing: 16) {
                Text("AUDIO SCRUBBER")
                    .sectionLabel()

                AudioScrubber(
                    progress: .constant(0.45),
                    currentTime: "3:42",
                    totalTime: "27:46"
                )
            }

            Divider()
                .background(Color.divider)

            // Chapter Progress
            VStack(alignment: .leading, spacing: 16) {
                Text("CHAPTER PROGRESS")
                    .sectionLabel()

                ChapterProgressIndicator(
                    currentChapter: 7,
                    totalChapters: 24,
                    progress: 0.62
                )
            }

            Divider()
                .background(Color.divider)

            // Book Spine Dots
            VStack(alignment: .leading, spacing: 16) {
                Text("BOOK SPINE PROGRESS DOTS")
                    .sectionLabel()

                BookSpineProgressDots(
                    totalChapters: 24,
                    completedChapters: 6,
                    currentChapter: 7
                )

                BookSpineProgressDots(
                    totalChapters: 50,
                    completedChapters: 25,
                    currentChapter: 26
                )
            }

            Divider()
                .background(Color.divider)

            // Loading Indicators
            VStack(alignment: .leading, spacing: 16) {
                Text("LOADING INDICATORS")
                    .sectionLabel()

                HStack(spacing: 24) {
                    LoadingIndicator(size: 30)
                    LoadingIndicator(size: 40)
                    LoadingIndicator(size: 50, color: .accentSecondary)
                }
            }

            Divider()
                .background(Color.divider)

            // Shimmer Effect
            VStack(alignment: .leading, spacing: 16) {
                Text("SHIMMER LOADING")
                    .sectionLabel()

                HStack(spacing: 16) {
                    ShimmerBookCard()
                    ShimmerBookCard()
                }
            }

            Divider()
                .background(Color.divider)

            // Processing Indicators
            VStack(alignment: .leading, spacing: 16) {
                Text("PROCESSING INDICATORS")
                    .sectionLabel()

                ProcessingIndicator(
                    message: "Importing EPUB...",
                    progress: nil
                )

                ProcessingIndicator(
                    message: "Generating embeddings...",
                    progress: 0.65
                )
            }
        }
        .padding()
    }
    .background(Color.backgroundPrimary)
}
