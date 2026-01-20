import SwiftUI

/// Main feed view showing top HackerNews stories - compact HN-style layout
struct FeedView: View {
    @Bindable var viewModel: FeedViewModel
    @State private var selectedStory: HNStory?
    @State private var safariURL: URL?
    @StateObject private var summarizer = SummarizationService()

    var body: some View {
        Group {
            if viewModel.showError, let error = viewModel.error {
                ErrorView(error: error) {
                    await viewModel.loadStories()
                }
            } else if viewModel.isLoading && !viewModel.hasStories {
                LoadingFeedView()
            } else {
                storyList
            }
        }
        .navigationTitle("Hacker News")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            toolbarContent
        }
        .refreshable {
            await viewModel.refreshStories()
        }
        .task {
            if viewModel.stories.isEmpty {
                await viewModel.loadStories()
            }
        }
        .safariSheet(url: $safariURL)
        .sheet(item: $selectedStory) { story in
            NavigationStack {
                ArticleDetailView(
                    viewModel: ArticleViewModel(
                        story: story,
                        summarizer: summarizer
                    )
                )
            }
        }
    }

    // MARK: - Story List

    private var storyList: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                // Header with last updated
                if let lastUpdated = viewModel.lastUpdatedText {
                    HStack {
                        Text(lastUpdated)
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                        Spacer()
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color(.systemGroupedBackground))
                }

                // Story rows - compact like HN
                ForEach(Array(viewModel.stories.enumerated()), id: \.element.id) { index, story in
                    VStack(spacing: 0) {
                        StoryCardView(
                            story: story,
                            rank: index + 1,
                            onReadTapped: {
                                if let url = story.contentURL {
                                    safariURL = url
                                }
                            },
                            onSummaryTapped: {
                                selectedStory = story
                            }
                        )

                        // Divider between items
                        if index < viewModel.stories.count - 1 {
                            Divider()
                                .padding(.leading, 50)
                        }
                    }
                }
            }
        }
        .background(Color(.systemBackground))
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            if viewModel.isRefreshing {
                ProgressView()
            } else {
                Button {
                    Task {
                        await viewModel.refreshStories()
                    }
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
            }
        }
    }
}

// MARK: - Previews
#Preview("Feed View") {
    NavigationStack {
        FeedView(viewModel: .preview)
    }
}

#Preview("Feed Loading") {
    NavigationStack {
        FeedView(viewModel: .loading)
    }
}

#Preview("Feed Error") {
    NavigationStack {
        FeedView(viewModel: .error)
    }
}
