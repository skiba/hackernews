import Foundation
import SwiftSoup

/// Service for extracting article content from web pages
actor ArticleExtractor {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    // MARK: - Public API

    /// Extracts article content from a URL
    /// - Parameter url: The URL to extract content from
    /// - Returns: An Article object with extracted content
    func extractArticle(from url: URL) async throws -> Article {
        let (data, response) = try await session.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw ExtractionError.invalidResponse
        }

        guard let html = String(data: data, encoding: .utf8) ??
                         String(data: data, encoding: .isoLatin1) else {
            throw ExtractionError.encodingError
        }

        return try extractContent(from: html, sourceURL: url)
    }

    /// Extracts content from raw HTML string
    /// - Parameters:
    ///   - html: The HTML string to parse
    ///   - sourceURL: The source URL for reference
    /// - Returns: An Article object
    func extractContent(from html: String, sourceURL: URL) throws -> Article {
        let document = try SwiftSoup.parse(html)

        // Extract title
        let title = try extractTitle(from: document)

        // Extract main content
        let content = try extractMainContent(from: document)

        return Article(
            title: title,
            content: content,
            sourceURL: sourceURL,
            extractedAt: Date()
        )
    }

    // MARK: - Private Methods

    /// Extracts the article title using multiple strategies
    private func extractTitle(from document: Document) throws -> String {
        // Try Open Graph title first
        if let ogTitle = try document.select("meta[property=og:title]").first()?.attr("content"),
           !ogTitle.isEmpty {
            return ogTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        // Try Twitter card title
        if let twitterTitle = try document.select("meta[name=twitter:title]").first()?.attr("content"),
           !twitterTitle.isEmpty {
            return twitterTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        // Try h1 tag
        if let h1 = try document.select("h1").first()?.text(),
           !h1.isEmpty {
            return h1.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        // Fall back to document title
        let title = try document.title()
        return title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Extracts the main article content
    private func extractMainContent(from document: Document) throws -> String {
        // Remove unwanted elements first
        try removeNoiseElements(from: document)

        // Try to find main content container using common selectors
        let contentSelectors = [
            "article",
            "[role=main]",
            "main",
            ".post-content",
            ".article-content",
            ".entry-content",
            ".content",
            "#content",
            ".post-body",
            ".article-body",
            ".story-body"
        ]

        for selector in contentSelectors {
            if let element = try document.select(selector).first() {
                let text = try extractText(from: element)
                if isValidContent(text) {
                    return text
                }
            }
        }

        // Fallback: use body with paragraph scoring
        if let body = document.body() {
            return try extractBestParagraphs(from: body)
        }

        throw ExtractionError.noContentFound
    }

    /// Removes elements that typically don't contain article content
    private func removeNoiseElements(from document: Document) throws {
        let noiseSelectors = [
            "script",
            "style",
            "noscript",
            "iframe",
            "nav",
            "header",
            "footer",
            "aside",
            ".sidebar",
            ".navigation",
            ".menu",
            ".comments",
            ".comment-section",
            ".social-share",
            ".advertisement",
            ".ad",
            ".ads",
            "[role=navigation]",
            "[role=banner]",
            "[role=complementary]",
            ".related-posts",
            ".newsletter",
            ".popup",
            ".modal"
        ]

        for selector in noiseSelectors {
            try document.select(selector).remove()
        }
    }

    /// Extracts clean text from an element
    private func extractText(from element: Element) throws -> String {
        let paragraphs = try element.select("p")
        var textParts: [String] = []

        for paragraph in paragraphs {
            let text = try paragraph.text().trimmingCharacters(in: .whitespacesAndNewlines)
            if !text.isEmpty && text.count > 20 {
                textParts.append(text)
            }
        }

        // If no paragraphs found, try getting all text
        if textParts.isEmpty {
            let allText = try element.text()
            return cleanText(allText)
        }

        return textParts.joined(separator: "\n\n")
    }

    /// Extracts the best paragraphs based on text density
    private func extractBestParagraphs(from body: Element) throws -> String {
        let paragraphs = try body.select("p")
        var scoredParagraphs: [(String, Int)] = []

        for paragraph in paragraphs {
            let text = try paragraph.text().trimmingCharacters(in: .whitespacesAndNewlines)

            // Score based on length and link density
            let linkCount = try paragraph.select("a").size()
            let wordCount = text.split(separator: " ").count

            // Skip short paragraphs or those with too many links
            guard wordCount > 10 else { continue }
            let linkDensity = Double(linkCount) / Double(wordCount)
            guard linkDensity < 0.3 else { continue }

            let score = wordCount - (linkCount * 10)
            if score > 0 {
                scoredParagraphs.append((text, score))
            }
        }

        // Sort by score and take top paragraphs
        let topParagraphs = scoredParagraphs
            .sorted { $0.1 > $1.1 }
            .prefix(20)
            .map { $0.0 }

        return topParagraphs.joined(separator: "\n\n")
    }

    /// Cleans extracted text
    private func cleanText(_ text: String) -> String {
        var cleaned = text

        // Remove excessive whitespace
        cleaned = cleaned.replacingOccurrences(
            of: "\\s+",
            with: " ",
            options: .regularExpression
        )

        // Remove common noise patterns
        let noisePatterns = [
            "Cookie Policy",
            "Privacy Policy",
            "Terms of Service",
            "Subscribe to our newsletter",
            "Sign up for our",
            "Follow us on"
        ]

        for pattern in noisePatterns {
            cleaned = cleaned.replacingOccurrences(of: pattern, with: "", options: .caseInsensitive)
        }

        return cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Validates if extracted content is meaningful
    private func isValidContent(_ text: String) -> Bool {
        let wordCount = text.split(separator: " ").count
        return wordCount > 50 // Minimum threshold for valid content
    }
}

// MARK: - Error Types
enum ExtractionError: LocalizedError {
    case invalidResponse
    case encodingError
    case parsingError
    case noContentFound

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Failed to fetch the article"
        case .encodingError:
            return "Could not decode the page content"
        case .parsingError:
            return "Failed to parse the HTML"
        case .noContentFound:
            return "Could not extract article content"
        }
    }
}
