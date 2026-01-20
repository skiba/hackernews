import SwiftUI

/// Root view with adaptive navigation for iPhone/iPad/Mac
struct ContentView: View {
    @State private var feedViewModel = FeedViewModel()
    @State private var selectedStoryID: Int?
    @State private var columnVisibility = NavigationSplitViewVisibility.all
    @StateObject private var summarizer = SummarizationService()

    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif

    var body: some View {
        #if os(iOS)
        if horizontalSizeClass == .regular {
            // iPad: Split view
            splitViewNavigation
        } else {
            // iPhone: Stack navigation
            stackNavigation
        }
        #else
        // macOS: Always split view
        splitViewNavigation
        #endif
    }

    // MARK: - iPhone Navigation (Stack)

    private var stackNavigation: some View {
        NavigationStack {
            FeedView(viewModel: feedViewModel)
        }
    }

    // MARK: - iPad/Mac Navigation (Split View)

    private var splitViewNavigation: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            // Sidebar: Story list
            sidebarContent
        } detail: {
            // Detail: Article view
            detailContent
        }
        .navigationSplitViewStyle(.balanced)
    }

    private var sidebarContent: some View {
        Group {
            if feedViewModel.showError, let error = feedViewModel.error {
                ErrorView(error: error) {
                    await feedViewModel.loadStories()
                }
            } else if feedViewModel.isLoading && !feedViewModel.hasStories {
                ProgressView("Loading stories...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(feedViewModel.stories, selection: $selectedStoryID) { story in
                    StoryRowView(story: story)
                        .tag(story.id)
                }
                .listStyle(.sidebar)
                .refreshable {
                    await feedViewModel.refreshStories()
                }
            }
        }
        .navigationTitle("Hacker News")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                if feedViewModel.isRefreshing {
                    ProgressView()
                } else {
                    Button {
                        Task {
                            await feedViewModel.refreshStories()
                        }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
        }
        .task {
            if feedViewModel.stories.isEmpty {
                await feedViewModel.loadStories()
            }
        }
    }

    @ViewBuilder
    private var detailContent: some View {
        if let storyID = selectedStoryID,
           let story = feedViewModel.story(with: storyID) {
            ArticleDetailView(
                viewModel: ArticleViewModel(
                    story: story,
                    summarizer: summarizer
                )
            )
        } else {
            // Empty state
            VStack(spacing: 16) {
                Image(systemName: "newspaper")
                    .font(.system(size: 60))
                    .foregroundStyle(.tertiary)

                Text("Select a story")
                    .font(.title2)
                    .foregroundStyle(.secondary)

                Text("Choose a story from the sidebar to see its summary")
                    .font(.body)
                    .foregroundStyle(.tertiary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

// MARK: - Previews
#Preview("iPhone") {
    ContentView()
}

#Preview("iPad") {
    ContentView()
        .previewDevice(PreviewDevice(rawValue: "iPad Pro (12.9-inch)"))
}
