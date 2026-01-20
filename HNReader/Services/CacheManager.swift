import Foundation
import SwiftData

/// Manager for caching article summaries using SwiftData
@MainActor
class CacheManager {
    private let modelContainer: ModelContainer
    private let modelContext: ModelContext

    init() throws {
        let schema = Schema([CachedSummary.self])
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )
        self.modelContainer = try ModelContainer(
            for: schema,
            configurations: [modelConfiguration]
        )
        self.modelContext = modelContainer.mainContext
    }

    // MARK: - Public API

    /// Retrieves a cached summary for a story if available and not expired
    /// - Parameter storyID: The HN story ID
    /// - Returns: The cached summary or nil if not found/expired
    func getCachedSummary(for storyID: Int) -> CachedSummary? {
        let predicate = #Predicate<CachedSummary> { $0.storyID == storyID }
        let descriptor = FetchDescriptor<CachedSummary>(predicate: predicate)

        do {
            let results = try modelContext.fetch(descriptor)
            guard let cached = results.first else { return nil }

            // Check if expired
            if cached.isExpired {
                modelContext.delete(cached)
                try? modelContext.save()
                return nil
            }

            return cached
        } catch {
            print("Cache fetch error: \(error)")
            return nil
        }
    }

    /// Saves a summary to the cache
    /// - Parameters:
    ///   - storyID: The HN story ID
    ///   - result: The summary result to cache
    ///   - articleWordCount: The word count of the article
    func cacheSummary(
        for storyID: Int,
        result: SummaryResult,
        articleWordCount: Int
    ) {
        // Check if already exists
        if let existing = getCachedSummary(for: storyID) {
            existing.summary = result.summary
            existing.keyPoints = result.keyPoints
            existing.cachedAt = Date()
            existing.articleWordCount = articleWordCount
        } else {
            let cached = CachedSummary(
                storyID: storyID,
                summary: result.summary,
                keyPoints: result.keyPoints,
                articleWordCount: articleWordCount
            )
            modelContext.insert(cached)
        }

        do {
            try modelContext.save()
        } catch {
            print("Cache save error: \(error)")
        }
    }

    /// Clears all expired cache entries
    func clearExpiredCache() {
        let expirationDate = Date().addingTimeInterval(
            -TimeInterval(Constants.Cache.summaryExpirationHours * 3600)
        )

        let predicate = #Predicate<CachedSummary> { $0.cachedAt < expirationDate }
        let descriptor = FetchDescriptor<CachedSummary>(predicate: predicate)

        do {
            let expired = try modelContext.fetch(descriptor)
            for item in expired {
                modelContext.delete(item)
            }
            try modelContext.save()
            print("Cleared \(expired.count) expired cache entries")
        } catch {
            print("Cache cleanup error: \(error)")
        }
    }

    /// Clears the entire cache
    func clearAllCache() {
        do {
            try modelContext.delete(model: CachedSummary.self)
            try modelContext.save()
        } catch {
            print("Cache clear error: \(error)")
        }
    }

    /// Returns cache statistics
    func cacheStats() -> (count: Int, totalSize: Int) {
        let descriptor = FetchDescriptor<CachedSummary>()

        do {
            let all = try modelContext.fetch(descriptor)
            let totalSize = all.reduce(0) { sum, item in
                sum + item.summary.utf8.count + item.keyPoints.joined().utf8.count
            }
            return (all.count, totalSize)
        } catch {
            return (0, 0)
        }
    }

    /// The model container for SwiftData (for use in App setup)
    var container: ModelContainer {
        modelContainer
    }
}
