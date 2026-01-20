import Foundation
import SwiftData

/// SwiftData model for caching article summaries
@Model
final class CachedSummary {
    /// Unique identifier matching the HN story ID
    @Attribute(.unique)
    var storyID: Int

    /// The generated summary text
    var summary: String

    /// Key points extracted from the article
    var keyPoints: [String]

    /// When the summary was generated
    var cachedAt: Date

    /// The article's word count at time of summarization
    var articleWordCount: Int

    init(
        storyID: Int,
        summary: String,
        keyPoints: [String] = [],
        articleWordCount: Int = 0
    ) {
        self.storyID = storyID
        self.summary = summary
        self.keyPoints = keyPoints
        self.cachedAt = Date()
        self.articleWordCount = articleWordCount
    }

    // MARK: - Computed Properties

    /// Whether this cached summary has expired
    var isExpired: Bool {
        let expirationInterval = TimeInterval(Constants.Cache.summaryExpirationHours * 3600)
        return Date().timeIntervalSince(cachedAt) > expirationInterval
    }

    /// Human-readable time since caching
    var cachedTimeAgo: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: cachedAt, relativeTo: Date())
    }
}

// MARK: - Summary Result
/// Result type for summarization operations
struct SummaryResult: Sendable {
    let summary: String
    let keyPoints: [String]

    static let empty = SummaryResult(summary: "", keyPoints: [])
}
