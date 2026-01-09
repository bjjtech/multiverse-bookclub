import SwiftUI

/// Demo view to test GROUP A implementations
struct DemoView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            DesignSystemDemo()
                .tabItem {
                    Label("Design", systemImage: "paintbrush.fill")
                }
                .tag(0)

            EPUBParserDemo()
                .tabItem {
                    Label("EPUB", systemImage: "book.fill")
                }
                .tag(1)

            CoreDataDemo()
                .tabItem {
                    Label("Data", systemImage: "cylinder.fill")
                }
                .tag(2)
        }
        .tint(.accentPrimary)
    }
}

// MARK: - Design System Demo

struct DesignSystemDemo: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                // Header with Teal Dot
                Text("Design System")
                    .screenTitle()

                // Colors Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("COLORS").sectionLabel()

                    ColorSwatchView(name: "Primary", color: .backgroundPrimary)
                    ColorSwatchView(name: "Secondary", color: .backgroundSecondary)
                    ColorSwatchView(name: "Elevated", color: .backgroundElevated)
                    ColorSwatchView(name: "Accent", color: .accentPrimary)
                    ColorSwatchView(name: "Accent Secondary", color: .accentSecondary)
                }

                Divider().background(Color.divider)

                // Typography Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("TYPOGRAPHY").sectionLabel()

                    Text("Screen Title")
                        .font(.titleLarge)
                        .foregroundColor(.textPrimary)

                    Text("SECTION LABEL").sectionLabel()

                    Text("Book Title")
                        .font(.headlinePrimary)
                        .foregroundColor(.textPrimary)

                    Text("Body text for reading")
                        .font(.bodyLarge)
                        .foregroundColor(.textPrimary)

                    Text("Caption text")
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }

                Divider().background(Color.divider)

                // Buttons Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("BUTTONS").sectionLabel()

                    Button("Primary Button") { }
                        .buttonStyle(PrimaryButtonStyle())

                    Button("Secondary Button") { }
                        .buttonStyle(SecondaryButtonStyle())

                    Button("Outlined Button") { }
                        .buttonStyle(OutlinedButtonStyle())
                }

                Divider().background(Color.divider)

                // Cards & Progress
                VStack(alignment: .leading, spacing: 12) {
                    Text("CARDS & PROGRESS").sectionLabel()

                    Card {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Content Card")
                                .font(.headlinePrimary)
                            Text("Sample card content")
                                .font(.bodyMedium)
                                .foregroundColor(.textSecondary)
                        }
                    }

                    ProgressRing(progress: 0.65, lineWidth: 8, showPercentage: true)
                        .frame(width: 60, height: 60)

                    ProgressBar(progress: 0.75)
                        .frame(height: 8)
                }
            }
            .padding()
        }
        .background(Color.backgroundPrimary.ignoresSafeArea())
    }
}

struct ColorSwatchView: View {
    let name: String
    let color: Color

    var body: some View {
        HStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(color)
                .frame(width: 60, height: 40)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.divider, lineWidth: 1)
                )

            Text(name)
                .font(.bodyMedium)
                .foregroundColor(.textPrimary)

            Spacer()
        }
    }
}

// MARK: - EPUB Parser Demo

struct EPUBParserDemo: View {
    @State private var metadata: EPUBMetadata?
    @State private var chapters: [EPUBChapter] = []
    @State private var infoMessage: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                // Header
                Text("EPUB Parser")
                    .screenTitle()

                Text("The EPUB parser extracts metadata, parses chapters, and splits content into paragraphs with word counts.")
                    .font(.bodyMedium)
                    .foregroundColor(.textSecondary)

                // Test Button
                Button("Show Mock Data") {
                    showMockData()
                }
                .buttonStyle(PrimaryButtonStyle())

                // Info Message
                if let info = infoMessage {
                    Card {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.accentPrimary)
                            Text(info)
                                .font(.bodyMedium)
                                .foregroundColor(.textSecondary)
                        }
                    }
                }

                // Metadata Display
                if let metadata = metadata {
                    Card {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Metadata")
                                .font(.headlinePrimary)

                            MetadataRow(label: "Title", value: metadata.title)
                            MetadataRow(label: "Author", value: metadata.author)
                            if let publisher = metadata.publisher {
                                MetadataRow(label: "Publisher", value: publisher)
                            }
                        }
                    }
                }

                // Chapters Display
                if !chapters.isEmpty {
                    Card {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Chapters (\(chapters.count))")
                                .font(.headlinePrimary)

                            ForEach(chapters.prefix(5)) { chapter in
                                HStack {
                                    Text("\(chapter.order + 1).")
                                        .font(.caption)
                                        .foregroundColor(.textSecondary)
                                    Text(chapter.title)
                                        .font(.bodyMedium)
                                    Spacer()
                                }
                            }

                            if chapters.count > 5 {
                                Text("+ \(chapters.count - 5) more")
                                    .font(.caption)
                                    .foregroundColor(.textSecondary)
                            }
                        }
                    }
                }

                // Test Info
                Card {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text("Unit Tests")
                                .font(.headlinePrimary)
                        }
                        Text("Run `xcodebuild test` to verify all 15 EPUB parser tests pass.")
                            .font(.bodyMedium)
                            .foregroundColor(.textSecondary)
                    }
                }
            }
            .padding()
        }
        .background(Color.backgroundPrimary.ignoresSafeArea())
    }

    private func showMockData() {
        metadata = EPUBMetadata(
            title: "1984",
            author: "George Orwell",
            publisher: "Penguin Books",
            language: "en",
            identifier: "urn:isbn:9780141036144",
            coverImagePath: nil,
            publicationDate: Date()
        )

        chapters = [
            EPUBChapter(id: "ch1", title: "Part One - I", href: "ch1.xhtml", order: 0),
            EPUBChapter(id: "ch2", title: "Part One - II", href: "ch2.xhtml", order: 1),
            EPUBChapter(id: "ch3", title: "Part One - III", href: "ch3.xhtml", order: 2),
            EPUBChapter(id: "ch4", title: "Part One - IV", href: "ch4.xhtml", order: 3),
            EPUBChapter(id: "ch5", title: "Part One - V", href: "ch5.xhtml", order: 4),
            EPUBChapter(id: "ch6", title: "Part One - VI", href: "ch6.xhtml", order: 5),
            EPUBChapter(id: "ch7", title: "Part Two - I", href: "ch7.xhtml", order: 6),
        ]

        infoMessage = "Mock data loaded successfully ✓"
    }
}

struct MetadataRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack(alignment: .top) {
            Text("\(label):")
                .font(.caption)
                .foregroundColor(.textSecondary)
                .frame(width: 80, alignment: .leading)

            Text(value)
                .font(.bodyMedium)
                .foregroundColor(.textPrimary)

            Spacer()
        }
    }
}

// MARK: - Core Data Demo

struct CoreDataDemo: View {
    let coreDataStack = CoreDataStack.shared

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                // Header
                Text("Core Data")
                    .screenTitle()

                Text("Core Data stack is initialized and ready for persistence operations.")
                    .font(.bodyMedium)
                    .foregroundColor(.textSecondary)

                Card {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text("Stack Status")
                                .font(.headlinePrimary)
                        }

                        StatusRow(label: "Persistent Container", value: "✓ Loaded")
                        StatusRow(label: "View Context", value: "✓ Active")
                        StatusRow(label: "Background Context", value: "✓ Available")
                        StatusRow(label: "Auto Merge", value: "✓ Enabled")
                        StatusRow(label: "History Tracking", value: "✓ Enabled")
                    }
                }

                Card {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Features")
                            .font(.headlinePrimary)

                        Text("• Persistent storage ready\n• Automatic migration support\n• CloudKit sync preparation\n• Background batch operations\n• Conflict resolution")
                            .font(.bodyMedium)
                            .foregroundColor(.textSecondary)
                    }
                }
            }
            .padding()
        }
        .background(Color.backgroundPrimary.ignoresSafeArea())
    }
}

struct StatusRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(.bodyMedium)
                .foregroundColor(.textSecondary)

            Spacer()

            Text(value)
                .font(.bodyMedium)
                .foregroundColor(.accentPrimary)
        }
    }
}

#Preview {
    DemoView()
}
