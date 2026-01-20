import Foundation
import SwiftUI

/// ViewModel for article detail view with summarization
@MainActor
@Observable
class ArticleViewModel {
    // MARK: - Properties
    let story: HNStory

    var article: Article?
    var summary: String = ""
    var keyPoints: [String] = []

    var isLoadingArticle = false
    var isLoadingSummary = false
    var articleError: Error?
    var summaryError: Error?

    // For streaming summary display
    var streamingText: String = ""

    // MARK: - Services
    private let extractor = ArticleExtractor()
    private let summarizer: SummarizationService
    private let cacheManager: CacheManager?

    // MARK: - Computed Properties

    var hasArticle: Bool {
        article != nil
    }

    var hasSummary: Bool {
        !summary.isEmpty
    }

    var displaySummary: String {
        // Show streaming text if available, otherwise final summary
        streamingText.isEmpty ? summary : streamingText
    }

    var isLoading: Bool {
        isLoadingArticle || isLoadingSummary
    }

    var canOpenArticle: Bool {
        story.hasExternalURL && story.contentURL != nil
    }

    var articleURL: URL? {
        story.contentURL
    }

    var hnCommentsURL: URL {
        story.hnURL
    }

    var readingTime: String? {
        guard let article = article else { return nil }
        let minutes = article.readingTimeMinutes
        return "\(minutes) min read"
    }

    // MARK: - Initialization

    init(story: HNStory, summarizer: SummarizationService, cacheManager: CacheManager? = nil) {
        self.story = story
        self.summarizer = summarizer
        self.cacheManager = cacheManager
    }

    // MARK: - Public Methods

    /// Loads and summarizes the article
    func loadArticleAndSummarize() async {
        // Check cache first
        if let cached = cacheManager?.getCachedSummary(for: story.id) {
            summary = cached.summary
            keyPoints = cached.keyPoints
            // Still try to load article for reading time, etc.
        }

        await loadArticle()

        // Only generate summary if not already loaded from cache
        if summary.isEmpty {
            await generateSummary()
        }
    }

    /// Loads the article content
    func loadArticle() async {
        guard let url = story.contentURL else {
            // For Ask HN posts without URL, use the text content
            if let text = story.text {
                article = Article(
                    title: story.title,
                    content: text,
                    sourceURL: story.hnURL,
                    extractedAt: Date()
                )
            }
            return
        }

        isLoadingArticle = true
        articleError = nil

        do {
            article = try await extractor.extractArticle(from: url)
        } catch {
            articleError = error
            print("Article extraction failed: \(error)")
        }

        isLoadingArticle = false
    }

    /// Generates a summary for the article
    func generateSummary() async {
        guard let article = article, article.shouldSummarize else {
            if let article = article {
                // Article too short, use content as summary
                summary = article.content
            }
            return
        }

        isLoadingSummary = true
        summaryError = nil
        streamingText = ""

        do {
            let result = try await summarizer.summarizeWithStreaming(
                article.contentForSummarization
            ) { [weak self] partialText in
                Task { @MainActor in
                    self?.streamingText = partialText
                }
            }

            summary = result.summary
            keyPoints = result.keyPoints
            streamingText = "" // Clear streaming text once complete

            // Cache the result
            cacheManager?.cacheSummary(
                for: story.id,
                result: result,
                articleWordCount: article.wordCount
            )
        } catch {
            summaryError = error
            print("Summarization failed: \(error)")

            // Fall back to simple extraction
            let sentences = article.content.components(separatedBy: ". ")
            summary = sentences.prefix(3).joined(separator: ". ")
            if !summary.hasSuffix(".") {
                summary += "."
            }
        }

        isLoadingSummary = false
    }

    /// Regenerates the summary (e.g., after user request)
    func regenerateSummary() async {
        summary = ""
        keyPoints = []
        streamingText = ""
        await generateSummary()
    }

    /// Creates share content for the story
    func shareContent() -> String {
        var content = "\(story.title)\n"
        if let url = story.contentURL {
            content += "\(url.absoluteString)\n"
        }
        content += "\nvia Hacker News: \(story.hnURL.absoluteString)"
        return content
    }
}

// MARK: - Preview Helper
extension ArticleViewModel {
    static var preview: ArticleViewModel {
        let vm = ArticleViewModel(
            story: HNStory.sample,
            summarizer: SummarizationService()
        )
        vm.article = Article.sample
        vm.summary = "This is a sample summary of the article that provides key insights about the content."
        vm.keyPoints = [
            "Swift continues to evolve with new features",
            "Foundation Models enable on-device AI",
            "The community is growing rapidly"
        ]
        return vm
    }

    static var loading: ArticleViewModel {
        let vm = ArticleViewModel(
            story: HNStory.sample,
            summarizer: SummarizationService()
        )
        vm.isLoadingArticle = true
        vm.isLoadingSummary = true
        return vm
    }
}
