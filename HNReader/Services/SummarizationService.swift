import Foundation
#if canImport(FoundationModels)
import FoundationModels
#endif

/// Service for generating article summaries using on-device LLM
@MainActor
class SummarizationService: ObservableObject {
    @Published var isAvailable: Bool = false
    @Published var availabilityMessage: String = ""

    init() {
        checkAvailability()
    }

    // MARK: - Availability

    /// Checks if on-device LLM is available
    func checkAvailability() {
        #if canImport(FoundationModels)
        let model = SystemLanguageModel.default

        switch model.availability {
        case .available:
            isAvailable = true
            availabilityMessage = "AI summarization available"
        case .unavailable(let reason):
            isAvailable = false
            switch reason {
            case .deviceNotSupported:
                availabilityMessage = "Device does not support on-device AI"
            case .modelNotReady:
                availabilityMessage = "AI model is downloading..."
            case .appleIntelligenceNotEnabled:
                availabilityMessage = "Enable Apple Intelligence in Settings"
            @unknown default:
                availabilityMessage = "AI unavailable"
            }
        @unknown default:
            isAvailable = false
            availabilityMessage = "AI status unknown"
        }
        #else
        isAvailable = false
        availabilityMessage = "AI summarization requires iOS 26+"
        #endif
    }

    // MARK: - Summarization

    /// Generates a summary for the given article content
    /// - Parameter content: The article text to summarize
    /// - Returns: A SummaryResult with summary and key points
    func summarize(_ content: String) async throws -> SummaryResult {
        #if canImport(FoundationModels)
        guard isAvailable else {
            return fallbackSummarize(content)
        }

        do {
            let session = LanguageModelSession(instructions: Constants.Summarization.systemPrompt)

            let prompt = """
            Please summarize the following article and extract key points:

            \(content.prefix(Constants.Summarization.maxContentLength))

            Respond in this format:
            SUMMARY: [2-3 sentence summary]

            KEY POINTS:
            - [point 1]
            - [point 2]
            - [point 3]
            """

            let response = try await session.respond(to: prompt)
            return parseResponse(response.content)
        } catch {
            print("LLM error: \(error)")
            return fallbackSummarize(content)
        }
        #else
        return fallbackSummarize(content)
        #endif
    }

    /// Generates a summary with streaming output
    /// - Parameters:
    ///   - content: The article text to summarize
    ///   - onUpdate: Callback for partial text updates
    /// - Returns: The final SummaryResult
    func summarizeWithStreaming(
        _ content: String,
        onUpdate: @escaping (String) -> Void
    ) async throws -> SummaryResult {
        #if canImport(FoundationModels)
        guard isAvailable else {
            let result = fallbackSummarize(content)
            onUpdate(result.summary)
            return result
        }

        do {
            let session = LanguageModelSession(instructions: Constants.Summarization.systemPrompt)

            let prompt = """
            Summarize this article concisely (2-3 sentences), then list 3-5 key points:

            \(content.prefix(Constants.Summarization.maxContentLength))
            """

            var fullText = ""

            let stream = session.streamResponse(to: prompt)
            for try await partialResponse in stream {
                fullText = partialResponse.content
                onUpdate(fullText)
            }

            return parseResponse(fullText)
        } catch {
            print("Streaming LLM error: \(error)")
            let result = fallbackSummarize(content)
            onUpdate(result.summary)
            return result
        }
        #else
        let result = fallbackSummarize(content)
        onUpdate(result.summary)
        return result
        #endif
    }

    // MARK: - Private Methods

    /// Parses the LLM response into structured summary and key points
    private func parseResponse(_ response: String) -> SummaryResult {
        var summary = ""
        var keyPoints: [String] = []

        let lines = response.components(separatedBy: .newlines)
        var inKeyPoints = false

        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)

            if trimmed.uppercased().hasPrefix("SUMMARY:") {
                summary = trimmed.replacingOccurrences(of: "SUMMARY:", with: "", options: .caseInsensitive)
                    .trimmingCharacters(in: .whitespaces)
                inKeyPoints = false
            } else if trimmed.uppercased().contains("KEY POINT") {
                inKeyPoints = true
            } else if inKeyPoints && (trimmed.hasPrefix("-") || trimmed.hasPrefix("•") || trimmed.hasPrefix("*")) {
                let point = trimmed
                    .trimmingCharacters(in: CharacterSet(charactersIn: "-•* "))
                    .trimmingCharacters(in: .whitespaces)
                if !point.isEmpty {
                    keyPoints.append(point)
                }
            } else if !inKeyPoints && !trimmed.isEmpty && summary.isEmpty {
                // If no explicit SUMMARY: prefix, treat first non-empty content as summary
                summary = trimmed
            }
        }

        // If parsing failed, use the whole response as summary
        if summary.isEmpty {
            summary = response.trimmingCharacters(in: .whitespacesAndNewlines)
            // Try to extract first 2-3 sentences
            let sentences = summary.components(separatedBy: ". ")
            if sentences.count > 3 {
                summary = sentences.prefix(3).joined(separator: ". ") + "."
            }
        }

        return SummaryResult(summary: summary, keyPoints: keyPoints)
    }

    /// Fallback summarization when LLM is not available
    /// Extracts the first few sentences of the content
    private func fallbackSummarize(_ content: String) -> SummaryResult {
        let sentences = content.components(separatedBy: ". ")
        let summaryCount = min(Constants.Summarization.fallbackSentenceCount, sentences.count)

        let summary = sentences.prefix(summaryCount).joined(separator: ". ")
        let finalSummary = summary.hasSuffix(".") ? summary : summary + "."

        // Extract simple key points from first few paragraphs
        let paragraphs = content.components(separatedBy: "\n\n")
        let keyPoints = paragraphs.prefix(3).compactMap { paragraph -> String? in
            let trimmed = paragraph.trimmingCharacters(in: .whitespacesAndNewlines)
            guard trimmed.count > 20 else { return nil }

            // Get first sentence of each paragraph
            if let firstSentence = trimmed.components(separatedBy: ". ").first {
                return String(firstSentence.prefix(150))
            }
            return nil
        }

        return SummaryResult(
            summary: finalSummary,
            keyPoints: keyPoints
        )
    }
}

// MARK: - Summarization Error
enum SummarizationError: LocalizedError {
    case modelNotAvailable
    case generationFailed(Error)

    var errorDescription: String? {
        switch self {
        case .modelNotAvailable:
            return "On-device AI is not available"
        case .generationFailed(let error):
            return "Failed to generate summary: \(error.localizedDescription)"
        }
    }
}
