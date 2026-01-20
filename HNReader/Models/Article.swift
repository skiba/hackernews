import Foundation

/// Represents extracted article content from a web page
struct Article: Sendable {
    /// The article's title (extracted from page or og:title)
    let title: String

    /// The main text content of the article
    let content: String

    /// The source URL of the article
    let sourceURL: URL

    /// When the content was extracted
    let extractedAt: Date

    // MARK: - Computed Properties

    /// Number of words in the content
    var wordCount: Int {
        content.split(separator: " ").count
    }

    /// Estimated reading time in minutes
    var readingTimeMinutes: Int {
        max(1, wordCount / 200) // Average reading speed ~200 wpm
    }

    /// A short preview of the content (first 200 characters)
    var preview: String {
        if content.count <= 200 {
            return content
        }
        let endIndex = content.index(content.startIndex, offsetBy: 200)
        return String(content[..<endIndex]) + "..."
    }

    /// Content truncated to fit LLM context limits
    var contentForSummarization: String {
        if content.count <= Constants.Summarization.maxContentLength {
            return content
        }
        let endIndex = content.index(content.startIndex, offsetBy: Constants.Summarization.maxContentLength)
        return String(content[..<endIndex])
    }

    /// Whether the content is long enough to warrant summarization
    var shouldSummarize: Bool {
        wordCount > 100
    }
}

// MARK: - Sample Data
extension Article {
    static let sample = Article(
        title: "The Future of Swift Development",
        content: """
        Swift has come a long way since its introduction in 2014. Today, it powers millions of apps across Apple's ecosystem and beyond. The language continues to evolve with each release, bringing new features that make development more efficient and code more expressive.

        Recent additions like Swift macros and the new Foundation Models framework have opened up exciting possibilities for developers. The ability to run large language models directly on device represents a significant shift in how we can build intelligent applications.

        Looking ahead, the Swift team has outlined an ambitious roadmap that includes further improvements to concurrency, better interoperability with other languages, and enhanced tooling support. These changes will make Swift an even more compelling choice for developers across all platforms.

        The community around Swift has also grown substantially. Open source projects, educational resources, and job opportunities continue to expand, making it an excellent time to be a Swift developer.
        """,
        sourceURL: URL(string: "https://example.com/swift-future")!,
        extractedAt: Date()
    )
}
