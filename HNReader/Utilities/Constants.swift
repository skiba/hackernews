import SwiftUI

enum Constants {
    // MARK: - API
    enum API {
        static let baseURL = "https://hacker-news.firebaseio.com/v0"
        static let topStoriesEndpoint = "/topstories.json"
        static let itemEndpoint = "/item"
        static let defaultStoryCount = 30
        static let maxConcurrentRequests = 10
    }

    // MARK: - URLs
    enum URLs {
        static let hackerNewsBase = "https://news.ycombinator.com"
        static func itemURL(id: Int) -> URL {
            URL(string: "\(hackerNewsBase)/item?id=\(id)")!
        }
    }

    // MARK: - Colors
    enum Colors {
        static let hnOrange = Color(hex: "FF6600")
        static let cardBackground = Color(.systemGray6)
        static let secondaryText = Color(.systemGray)
    }

    // MARK: - Summarization
    enum Summarization {
        static let systemPrompt = """
        You are a concise news summarizer. Your task is to:
        1. Read the article content provided
        2. Generate a clear, informative summary in 2-3 sentences
        3. Extract 3-5 key points as bullet points

        Focus on the main topic, key findings, and why it matters.
        Be factual and avoid sensationalism.
        """

        static let maxContentLength = 8000 // Characters to send to LLM
        static let fallbackSentenceCount = 3
    }

    // MARK: - Cache
    enum Cache {
        static let summaryExpirationHours = 24
    }

    // MARK: - UI
    enum UI {
        static let cardCornerRadius: CGFloat = 12
        static let cardPadding: CGFloat = 16
        static let defaultSpacing: CGFloat = 12
        static let iconSize: CGFloat = 16
    }
}

// MARK: - Color Extension for Hex
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
