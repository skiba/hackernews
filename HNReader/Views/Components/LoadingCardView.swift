import SwiftUI

/// Compact skeleton loading row - matches HN style
struct LoadingCardView: View {
    let rank: Int

    init(rank: Int = 1) {
        self.rank = rank
    }

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            // Rank placeholder
            Text("\(rank).")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(width: 28, alignment: .trailing)

            VStack(alignment: .leading, spacing: 6) {
                // Title placeholder
                ShimmerView()
                    .frame(height: 15)
                ShimmerView()
                    .frame(width: 220, height: 15)

                // Meta placeholder
                HStack(spacing: 8) {
                    ShimmerView()
                        .frame(width: 45, height: 11)
                    ShimmerView()
                        .frame(width: 55, height: 11)
                    ShimmerView()
                        .frame(width: 35, height: 11)
                    ShimmerView()
                        .frame(width: 65, height: 11)
                }
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
    }
}

/// Shimmer effect view
struct ShimmerView: View {
    @State private var isAnimating = false

    private let gradient = Gradient(colors: [
        Color.gray.opacity(0.12),
        Color.gray.opacity(0.22),
        Color.gray.opacity(0.12)
    ])

    var body: some View {
        GeometryReader { geometry in
            LinearGradient(
                gradient: gradient,
                startPoint: .leading,
                endPoint: .trailing
            )
            .mask(
                RoundedRectangle(cornerRadius: 3)
            )
            .offset(x: isAnimating ? geometry.size.width : -geometry.size.width)
            .animation(
                Animation.linear(duration: 1.2)
                    .repeatForever(autoreverses: false),
                value: isAnimating
            )
        }
        .clipShape(RoundedRectangle(cornerRadius: 3))
        .onAppear {
            isAnimating = true
        }
    }
}

/// Multiple loading rows for feed - compact style
struct LoadingFeedView: View {
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(1..<16) { index in
                    VStack(spacing: 0) {
                        LoadingCardView(rank: index)

                        if index < 15 {
                            Divider()
                                .padding(.leading, 50)
                        }
                    }
                }
            }
        }
        .background(Color(.systemBackground))
    }
}

// MARK: - Previews
#Preview("Loading Card") {
    VStack(spacing: 0) {
        LoadingCardView(rank: 1)
        Divider().padding(.leading, 50)
        LoadingCardView(rank: 2)
        Divider().padding(.leading, 50)
        LoadingCardView(rank: 3)
    }
}

#Preview("Loading Feed") {
    LoadingFeedView()
}
