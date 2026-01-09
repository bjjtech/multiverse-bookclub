import SwiftUI

/// Displays import progress for EPUB files
struct ImportProgressView: View {
    let progress: ImportProgress

    var body: some View {
        VStack(spacing: 16) {
            // Progress indicator
            ProgressView(value: progress.progress) {
                Text(phaseTitle)
                    .font(.headline)
            }
            .progressViewStyle(.linear)

            // Status message
            Text(progress.message)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            // Phase icon
            phaseIcon
                .font(.system(size: 40))
                .foregroundColor(phaseColor)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(radius: 8)
    }

    private var phaseTitle: String {
        switch progress.phase {
        case .parsing:
            return "Opening..."
        case .extractingMetadata:
            return "Reading Info..."
        case .extractingChapters:
            return "Loading Chapters..."
        case .processingContent:
            return "Processing..."
        case .savingToDatabase:
            return "Saving..."
        case .completed:
            return "Complete!"
        case .failed:
            return "Failed"
        }
    }

    private var phaseIcon: Image {
        switch progress.phase {
        case .parsing, .extractingMetadata, .extractingChapters:
            return Image(systemName: "book.fill")
        case .processingContent:
            return Image(systemName: "gear")
        case .savingToDatabase:
            return Image(systemName: "arrow.down.doc.fill")
        case .completed:
            return Image(systemName: "checkmark.circle.fill")
        case .failed:
            return Image(systemName: "xmark.circle.fill")
        }
    }

    private var phaseColor: Color {
        switch progress.phase {
        case .completed:
            return .green
        case .failed:
            return .red
        default:
            return .blue
        }
    }
}

#Preview {
    ImportProgressView(
        progress: ImportProgress(
            phase: .processingContent,
            progress: 0.65,
            message: "Processing chapter 5 of 10..."
        )
    )
    .padding()
}
