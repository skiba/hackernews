import Foundation

/// Service for fetching data from the HackerNews API
actor HackerNewsService {
    private let session: URLSession
    private let decoder: JSONDecoder

    init(session: URLSession = .shared) {
        self.session = session
        self.decoder = JSONDecoder()
    }

    // MARK: - Public API

    /// Fetches the IDs of top stories
    /// - Parameter limit: Maximum number of story IDs to return (default: 30)
    /// - Returns: Array of story IDs
    func fetchTopStoryIDs(limit: Int = Constants.API.defaultStoryCount) async throws -> [Int] {
        let url = URL(string: "\(Constants.API.baseURL)\(Constants.API.topStoriesEndpoint)")!
        let (data, response) = try await session.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw HNError.invalidResponse
        }

        let allIDs = try decoder.decode([Int].self, from: data)
        return Array(allIDs.prefix(limit))
    }

    /// Fetches a single story by ID
    /// - Parameter id: The story ID
    /// - Returns: The HNStory object
    func fetchStory(id: Int) async throws -> HNStory {
        let url = URL(string: "\(Constants.API.baseURL)\(Constants.API.itemEndpoint)/\(id).json")!
        let (data, response) = try await session.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw HNError.invalidResponse
        }

        return try decoder.decode(HNStory.self, from: data)
    }

    /// Fetches multiple stories concurrently with rate limiting
    /// - Parameter ids: Array of story IDs to fetch
    /// - Returns: Array of HNStory objects (in order of input IDs)
    func fetchStories(ids: [Int]) async throws -> [HNStory] {
        // Use TaskGroup for concurrent fetching with rate limiting
        try await withThrowingTaskGroup(of: (Int, HNStory?).self) { group in
            var stories: [Int: HNStory] = [:]

            // Add tasks in batches to respect rate limiting
            for (index, id) in ids.enumerated() {
                // Limit concurrent requests
                if index > 0 && index % Constants.API.maxConcurrentRequests == 0 {
                    // Wait for current batch to complete
                    for try await (storyId, story) in group {
                        if let story = story {
                            stories[storyId] = story
                        }
                    }
                }

                group.addTask {
                    do {
                        let story = try await self.fetchStory(id: id)
                        return (id, story)
                    } catch {
                        // Log error but don't fail the entire batch
                        print("Failed to fetch story \(id): \(error)")
                        return (id, nil)
                    }
                }
            }

            // Collect remaining results
            for try await (storyId, story) in group {
                if let story = story {
                    stories[storyId] = story
                }
            }

            // Return stories in original order
            return ids.compactMap { stories[$0] }
        }
    }

    /// Fetches top stories with full details
    /// - Parameter count: Number of stories to fetch
    /// - Returns: Array of HNStory objects
    func fetchTopStories(count: Int = Constants.API.defaultStoryCount) async throws -> [HNStory] {
        let ids = try await fetchTopStoryIDs(limit: count)
        return try await fetchStories(ids: ids)
    }
}

// MARK: - Error Types
enum HNError: LocalizedError {
    case invalidResponse
    case decodingError
    case networkError(Error)

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Invalid response from HackerNews API"
        case .decodingError:
            return "Failed to decode response"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        }
    }
}
