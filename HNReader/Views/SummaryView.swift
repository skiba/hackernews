import SwiftUI

/// View for displaying AI-generated summary with key points
struct SummaryView: View {
    let summary: String
    let keyPoints: [String]
    let isLoading: Bool
    let isAIAvailable: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                Label("AI Summary", systemImage: "sparkles")
                    .font(.headline)
                    .foregroundStyle(Constants.Colors.hnOrange)

                Spacer()

                if !isAIAvailable {
                    Text("Basic")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.gray.opacity(0.2))
                        .clipShape(Capsule())
                }
            }

            // Summary content
            if isLoading {
                SummaryLoadingView()
            } else if summary.isEmpty {
                Text("Summary not available")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .italic()
            } else {
                Text(summary)
                    .font(.body)
                    .foregroundStyle(.primary)
                    .lineSpacing(4)
            }

            // Key points
            if !keyPoints.isEmpty {
                Divider()

                VStack(alignment: .leading, spacing: 8) {
                    Text("Key Points")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.secondary)

                    ForEach(keyPoints, id: \.self) { point in
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "circle.fill")
                                .font(.system(size: 6))
                                .foregroundStyle(Constants.Colors.hnOrange)
                                .padding(.top, 6)

                            Text(point)
                                .font(.callout)
                                .foregroundStyle(.primary)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: Constants.UI.cardCornerRadius))
    }
}

/// Loading state for summary
struct SummaryLoadingView: View {
    @State private var dotCount = 0

    private let timer = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()

    var body: some View {
        HStack(spacing: 4) {
            Text("Generating summary")
                .font(.body)
                .foregroundStyle(.secondary)

            Text(String(repeating: ".", count: dotCount))
                .font(.body)
                .foregroundStyle(.secondary)
                .frame(width: 20, alignment: .leading)
        }
        .onReceive(timer) { _ in
            dotCount = (dotCount + 1) % 4
        }
    }
}

/// Streaming summary view with typing effect
struct StreamingSummaryView: View {
    let text: String
    @State private var displayedText = ""
    @State private var currentIndex = 0

    var body: some View {
        Text(displayedText)
            .font(.body)
            .foregroundStyle(.primary)
            .lineSpacing(4)
            .onChange(of: text) { _, newValue in
                // When new text arrives, display it immediately
                // (streaming is handled by the ViewModel)
                displayedText = newValue
            }
            .onAppear {
                displayedText = text
            }
    }
}

/// Compact summary preview for cards
struct SummaryPreviewView: View {
    let summary: String
    let isLoading: Bool

    var body: some View {
        if isLoading {
            HStack(spacing: 4) {
                ProgressView()
                    .scaleEffect(0.7)
                Text("Summarizing...")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        } else if !summary.isEmpty {
            Text(summary)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
    }
}

// MARK: - Previews
#Preview("Summary View") {
    SummaryView(
        summary: "This article discusses the future of Swift development and how the Foundation Models framework enables powerful on-device AI capabilities for iOS and macOS applications.",
        keyPoints: [
            "Swift macros provide powerful metaprogramming capabilities",
            "Foundation Models run entirely on-device for privacy",
            "The Swift community continues to grow rapidly"
        ],
        isLoading: false,
        isAIAvailable: true
    )
    .padding()
}

#Preview("Summary Loading") {
    SummaryView(
        summary: "",
        keyPoints: [],
        isLoading: true,
        isAIAvailable: true
    )
    .padding()
}

#Preview("Summary Preview") {
    VStack(spacing: 20) {
        SummaryPreviewView(
            summary: "This article discusses the future of Swift development...",
            isLoading: false
        )

        SummaryPreviewView(
            summary: "",
            isLoading: true
        )
    }
    .padding()
}
