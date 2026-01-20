import Foundation

/// Represents a story from the HackerNews API
struct HNStory: Codable, Identifiable, Hashable, Sendable {
    let id: Int
    let title: String
    let url: String?
    let score: Int
    let by: String
    let time: Int
    let descendants: Int?
    let type: String
    let text: String? // For Ask HN posts without external URL
    let kids: [Int]?

    // MARK: - Computed Properties

    /// Extracts the domain from the URL (e.g., "github.com")
    var domain: String? {
        guard let urlString = url,
              let url = URL(string: urlString),
              let host = url.host else {
            return nil
        }
        // Remove "www." prefix if present
        return host.hasPrefix("www.") ? String(host.dropFirst(4)) : host
    }

    /// Returns the Unix timestamp as a Date
    var date: Date {
        Date(timeIntervalSince1970: TimeInterval(time))
    }

    /// Returns a human-readable relative time string (e.g., "2 hours ago")
    var timeAgo: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }

    /// URL to the HackerNews discussion page
    var hnURL: URL {
        Constants.URLs.itemURL(id: id)
    }

    /// The URL to fetch article content from (external URL or HN page for text posts)
    var contentURL: URL? {
        if let urlString = url {
            return URL(string: urlString)
        }
        return nil
    }

    /// Number of comments (defaults to 0 if nil)
    var commentCount: Int {
        descendants ?? 0
    }

    /// Whether this is an Ask HN or Show HN post
    var isAskHN: Bool {
        title.hasPrefix("Ask HN:")
    }

    var isShowHN: Bool {
        title.hasPrefix("Show HN:")
    }

    /// Whether this story has an external URL (vs text-only post)
    var hasExternalURL: Bool {
        url != nil && !url!.isEmpty
    }
}

// MARK: - Sample Data for Previews
extension HNStory {
    static let sample = HNStory(
        id: 12345678,
        title: "Show HN: I built a neural network that writes Swift code",
        url: "https://github.com/example/swift-neural",
        score: 342,
        by: "developer123",
        time: Int(Date().timeIntervalSince1970) - 7200, // 2 hours ago
        descendants: 89,
        type: "story",
        text: nil,
        kids: [1, 2, 3]
    )

    static let sampleAskHN = HNStory(
        id: 12345679,
        title: "Ask HN: What's your favorite debugging technique?",
        url: nil,
        score: 156,
        by: "curious_dev",
        time: Int(Date().timeIntervalSince1970) - 3600, // 1 hour ago
        descendants: 234,
        type: "story",
        text: "I'm curious what techniques everyone uses for debugging complex issues...",
        kids: [4, 5, 6]
    )

    static let samples: [HNStory] = [
        sample,
        sampleAskHN,
        HNStory(
            id: 12345680,
            title: "The future of web development: What to expect in 2026",
            url: "https://techblog.example.com/future-web-2026",
            score: 567,
            by: "webdev_expert",
            time: Int(Date().timeIntervalSince1970) - 14400,
            descendants: 178,
            type: "story",
            text: nil,
            kids: nil
        )
    ]
}
