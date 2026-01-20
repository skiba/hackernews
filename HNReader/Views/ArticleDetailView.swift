import SwiftUI

/// Detail view for an article with summary and actions
struct ArticleDetailView: View {
    @Bindable var viewModel: ArticleViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var safariURL: URL?
    @StateObject private var summarizer = SummarizationService()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                headerSection

                Divider()

                // Summary section
                summarySection

                // Action buttons
                actionButtons

                // Article info
                if let article = viewModel.article {
                    articleInfoSection(article)
                }
            }
            .padding()
        }
        .navigationTitle("Article")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            toolbarContent
        }
        .task {
            await viewModel.loadArticleAndSummarize()
        }
        .safariSheet(url: $safariURL)
    }

    // MARK: - Header Section

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Title
            Text(viewModel.story.title)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(.primary)

            // Metadata
            HStack(spacing: 16) {
                // Domain
                if let domain = viewModel.story.domain {
                    Label(domain, systemImage: "globe")
                        .font(.caption)
                        .foregroundStyle(Constants.Colors.hnOrange)
                }

                // Author
                Label(viewModel.story.by, systemImage: "person")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                // Score
                Label("\(viewModel.story.score) points", systemImage: "arrow.up")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 16) {
                // Comments
                Label("\(viewModel.story.commentCount) comments", systemImage: "bubble.right")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                // Time
                Text(viewModel.story.timeAgo)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                // Reading time
                if let readingTime = viewModel.readingTime {
                    Label(readingTime, systemImage: "clock")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    // MARK: - Summary Section

    private var summarySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            if viewModel.isLoadingSummary {
                SummaryView(
                    summary: viewModel.streamingText,
                    keyPoints: [],
                    isLoading: viewModel.streamingText.isEmpty,
                    isAIAvailable: summarizer.isAvailable
                )
            } else {
                SummaryView(
                    summary: viewModel.summary,
                    keyPoints: viewModel.keyPoints,
                    isLoading: false,
                    isAIAvailable: summarizer.isAvailable
                )
            }

            // Regenerate button
            if viewModel.hasSummary && summarizer.isAvailable {
                Button {
                    Task {
                        await viewModel.regenerateSummary()
                    }
                } label: {
                    Label("Regenerate Summary", systemImage: "arrow.clockwise")
                        .font(.caption)
                }
                .buttonStyle(.borderless)
                .tint(.secondary)
            }
        }
    }

    // MARK: - Action Buttons

    private var actionButtons: some View {
        VStack(spacing: 12) {
            // Primary: Read Full Article
            if viewModel.canOpenArticle, let url = viewModel.articleURL {
                Button {
                    safariURL = url
                } label: {
                    HStack {
                        Image(systemName: "safari")
                        Text("Read Full Article")
                    }
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .tint(Constants.Colors.hnOrange)
            }

            // Secondary: View on HN
            Button {
                safariURL = viewModel.hnCommentsURL
            } label: {
                HStack {
                    Image(systemName: "bubble.left.and.bubble.right")
                    Text("View \(viewModel.story.commentCount) Comments on HN")
                }
                .font(.subheadline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
            }
            .buttonStyle(.bordered)
            .tint(.secondary)

            // Open in external browser
            if viewModel.canOpenArticle, let url = viewModel.articleURL {
                Button {
                    openURL(url)
                } label: {
                    HStack {
                        Image(systemName: "arrow.up.right.square")
                        Text("Open in Browser")
                    }
                    .font(.caption)
                }
                .buttonStyle(.borderless)
                .tint(.secondary)
            }
        }
    }

    // MARK: - Article Info Section

    private func articleInfoSection(_ article: Article) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Divider()

            Text("Article Info")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)

            HStack(spacing: 20) {
                Label("\(article.wordCount) words", systemImage: "text.word.spacing")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Label("\(article.readingTimeMinutes) min read", systemImage: "clock")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Done") {
                dismiss()
            }
        }

        ToolbarItem(placement: .primaryAction) {
            Menu {
                if let url = viewModel.articleURL {
                    ShareLink(item: url) {
                        Label("Share Article", systemImage: "square.and.arrow.up")
                    }
                }

                ShareLink(item: viewModel.hnCommentsURL) {
                    Label("Share HN Link", systemImage: "link")
                }

                Divider()

                Button {
                    copyToClipboard(viewModel.shareContent())
                } label: {
                    Label("Copy All", systemImage: "doc.on.doc")
                }
            } label: {
                Image(systemName: "square.and.arrow.up")
            }
        }
    }

    private func copyToClipboard(_ text: String) {
        #if os(iOS)
        UIPasteboard.general.string = text
        #elseif os(macOS)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        #endif
    }
}

// MARK: - Previews
#Preview("Article Detail") {
    NavigationStack {
        ArticleDetailView(viewModel: .preview)
    }
}

#Preview("Article Loading") {
    NavigationStack {
        ArticleDetailView(viewModel: .loading)
    }
}
