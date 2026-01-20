import Foundation
import SwiftUI

// MARK: - Date Extensions
extension Date {
    /// Returns a relative time string (e.g., "2h ago", "3d ago")
    var relativeTimeString: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: self, relativeTo: Date())
    }

    /// Returns a formatted date string
    var formattedString: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: self)
    }
}

// MARK: - String Extensions
extension String {
    /// Extracts the domain from a URL string
    var extractedDomain: String? {
        guard let url = URL(string: self),
              let host = url.host else {
            return nil
        }
        return host.hasPrefix("www.") ? String(host.dropFirst(4)) : host
    }

    /// Truncates the string to a maximum length with ellipsis
    func truncated(to maxLength: Int) -> String {
        if count <= maxLength {
            return self
        }
        let endIndex = index(startIndex, offsetBy: maxLength - 3)
        return String(self[..<endIndex]) + "..."
    }

    /// Removes HTML tags from the string
    var strippedHTML: String {
        replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
    }

    /// Extracts the first N sentences from the string
    func firstSentences(_ count: Int) -> String {
        let sentences = components(separatedBy: ". ")
        let selected = sentences.prefix(count).joined(separator: ". ")
        return selected.hasSuffix(".") ? selected : selected + "."
    }
}

// MARK: - View Extensions
extension View {
    /// Applies a card-like style to the view
    func cardStyle() -> some View {
        self
            .padding(Constants.UI.cardPadding)
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: Constants.UI.cardCornerRadius))
            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }

    /// Conditionally applies a modifier
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
}

// MARK: - URL Extensions
extension URL {
    /// Extracts the domain from the URL
    var domain: String? {
        guard let host = host else { return nil }
        return host.hasPrefix("www.") ? String(host.dropFirst(4)) : host
    }
}

// MARK: - Int Extensions
extension Int {
    /// Formats the number with K/M suffix for large numbers
    var abbreviated: String {
        if self >= 1_000_000 {
            return String(format: "%.1fM", Double(self) / 1_000_000)
        } else if self >= 1_000 {
            return String(format: "%.1fK", Double(self) / 1_000)
        }
        return "\(self)"
    }
}

// MARK: - Task Extensions
extension Task where Success == Never, Failure == Never {
    /// Sleeps for the given duration in seconds
    static func sleep(seconds: Double) async throws {
        let nanoseconds = UInt64(seconds * 1_000_000_000)
        try await Task.sleep(nanoseconds: nanoseconds)
    }
}
