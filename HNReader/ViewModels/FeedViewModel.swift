import Foundation
import SwiftUI

/// ViewModel for the main feed view
@MainActor
@Observable
class FeedViewModel {
    // MARK: - Published Properties
    var stories: [HNStory] = []
    var isLoading = false
    var isRefreshing = false
    var error: Error?
    var lastUpdated: Date?

    // MARK: - Services
    private let hnService = HackerNewsService()

    // MARK: - Computed Properties

    var hasStories: Bool {
        !stories.isEmpty
    }

    var showError: Bool {
        error != nil && stories.isEmpty
    }

    var lastUpdatedText: String? {
        guard let date = lastUpdated else { return nil }
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return "Updated \(formatter.localizedString(for: date, relativeTo: Date()))"
    }

    // MARK: - Public Methods

    /// Loads top stories from HackerNews
    func loadStories() async {
        guard !isLoading else { return }

        isLoading = true
        error = nil

        do {
            let fetchedStories = try await hnService.fetchTopStories(
                count: Constants.API.defaultStoryCount
            )
            stories = fetchedStories
            lastUpdated = Date()
        } catch {
            self.error = error
            print("Failed to load stories: \(error)")
        }

        isLoading = false
    }

    /// Refreshes stories (pull-to-refresh)
    func refreshStories() async {
        guard !isRefreshing else { return }

        isRefreshing = true
        error = nil

        do {
            let fetchedStories = try await hnService.fetchTopStories(
                count: Constants.API.defaultStoryCount
            )
            stories = fetchedStories
            lastUpdated = Date()
        } catch {
            self.error = error
            print("Failed to refresh stories: \(error)")
        }

        isRefreshing = false
    }

    /// Loads more stories (pagination)
    func loadMoreStories() async {
        // Could implement pagination here if needed
        // For now, we just load the top 30
    }

    /// Clears any error state
    func clearError() {
        error = nil
    }

    /// Gets a specific story by ID
    func story(with id: Int) -> HNStory? {
        stories.first { $0.id == id }
    }
}

// MARK: - Preview Helper
extension FeedViewModel {
    static var preview: FeedViewModel {
        let vm = FeedViewModel()
        vm.stories = HNStory.samples
        vm.lastUpdated = Date()
        return vm
    }

    static var loading: FeedViewModel {
        let vm = FeedViewModel()
        vm.isLoading = true
        return vm
    }

    static var error: FeedViewModel {
        let vm = FeedViewModel()
        vm.error = HNError.networkError(URLError(.notConnectedToInternet))
        return vm
    }
}
