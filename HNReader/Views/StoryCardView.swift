import SwiftUI

/// Compact story row - HN-style layout with rank number
struct StoryCardView: View {
    let story: HNStory
    let rank: Int
    let onReadTapped: () -> Void
    let onSummaryTapped: () -> Void

    @Environment(\.openURL) private var openURL

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            // Rank number
            Text("\(rank).")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(width: 26, alignment: .trailing)

            // Content
            VStack(alignment: .leading, spacing: 4) {
                // Title + domain flowing together (like HN website)
                // Tap to open article in browser
                titleWithDomain
                    .contentShape(Rectangle())
                    .onTapGesture {
                        if story.hasExternalURL {
                            onReadTapped()
                        } else {
                            onSummaryTapped() // For Ask HN posts without URL
                        }
                    }

                // Meta row
                HStack(spacing: 4) {
                    // Score
                    Text("\(story.score) pts")
                        .font(.caption)
                        .foregroundStyle(Constants.Colors.hnOrange)

                    Text("•")
                        .font(.caption)
                        .foregroundStyle(.tertiary)

                    // Author
                    Text(story.by)
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text("•")
                        .font(.caption)
                        .foregroundStyle(.tertiary)

                    // Time
                    Text(story.timeAgo)
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text("•")
                        .font(.caption)
                        .foregroundStyle(.tertiary)

                    // Comments - tappable
                    Button {
                        openURL(story.hnURL)
                    } label: {
                        Text("\(story.commentCount) comments")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    // Quick actions - small icon buttons
                    if story.hasExternalURL {
                        Button {
                            onReadTapped()
                        } label: {
                            Image(systemName: "safari")
                                .font(.caption)
                                .foregroundStyle(Constants.Colors.hnOrange)
                        }
                        .buttonStyle(.plain)
                    }

                    Button {
                        onSummaryTapped()
                    } label: {
                        Image(systemName: "sparkles")
                            .font(.caption)
                            .foregroundStyle(Constants.Colors.hnOrange)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 10)
        .background(Color(.systemBackground))
        .contextMenu {
            contextMenuContent
        }
    }

    // MARK: - Title with Domain (flowing text like HN)

    private var titleWithDomain: some View {
        Group {
            if let domain = story.domain {
                // Title + domain as flowing text
                Text(story.title)
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                + Text(" ")
                + Text("(\(domain))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                // Just title (Ask HN, etc.)
                Text(story.title)
                    .font(.subheadline)
                    .foregroundStyle(.primary)
            }
        }
        .fixedSize(horizontal: false, vertical: true) // Allow full height, wrap text
        .multilineTextAlignment(.leading)
    }

    // MARK: - Context Menu

    @ViewBuilder
    private var contextMenuContent: some View {
        Button {
            onSummaryTapped()
        } label: {
            Label("View Summary", systemImage: "sparkles")
        }

        if story.hasExternalURL, let url = story.contentURL {
            Button {
                onReadTapped()
            } label: {
                Label("Read Article", systemImage: "doc.text")
            }

            Button {
                openURL(url)
            } label: {
                Label("Open in Browser", systemImage: "safari")
            }
        }

        Button {
            openURL(story.hnURL)
        } label: {
            Label("View on Hacker News", systemImage: "bubble.left.and.bubble.right")
        }

        Divider()

        if let url = story.contentURL {
            ShareLink(item: url) {
                Label("Share Article", systemImage: "square.and.arrow.up")
            }
        }

        Button {
            copyToClipboard(story.title)
        } label: {
            Label("Copy Title", systemImage: "doc.on.doc")
        }

        if let url = story.contentURL {
            Button {
                copyToClipboard(url.absoluteString)
            } label: {
                Label("Copy Link", systemImage: "link")
            }
        }
    }

    private func copyToClipboard(_ text: String) {
        #if os(iOS)
        UIPasteboard.general.string = text
        #elseif os(macOS)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        #endif
    }
}

/// Even more compact version for sidebar/list
struct StoryRowView: View {
    let story: HNStory

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            // Title + domain flowing
            Group {
                if let domain = story.domain {
                    Text(story.title)
                        .font(.subheadline)
                    + Text(" ")
                    + Text("(\(domain))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Text(story.title)
                        .font(.subheadline)
                }
            }
            .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 6) {
                Text("\(story.score) pts")
                    .font(.caption2)
                    .foregroundStyle(.secondary)

                Text("\(story.commentCount) comments")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }
}

// MARK: - Previews
#Preview("Story Card - Compact") {
    VStack(spacing: 0) {
        StoryCardView(
            story: HNStory.sample,
            rank: 1,
            onReadTapped: {},
            onSummaryTapped: {}
        )
        Divider().padding(.leading, 45)

        StoryCardView(
            story: HNStory.sampleAskHN,
            rank: 2,
            onReadTapped: {},
            onSummaryTapped: {}
        )
        Divider().padding(.leading, 45)

        StoryCardView(
            story: HNStory.samples[2],
            rank: 3,
            onReadTapped: {},
            onSummaryTapped: {}
        )
    }
    .background(Color(.systemBackground))
}

#Preview("Story Row") {
    List {
        StoryRowView(story: HNStory.sample)
        StoryRowView(story: HNStory.sampleAskHN)
    }
}
