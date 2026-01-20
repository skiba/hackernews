import SwiftUI

/// App Icon Design - Run in SwiftUI Preview to see the icon
/// Export as PNG at 1024x1024 for App Store
struct AppIconView: View {
    var body: some View {
        ZStack {
            // Background gradient - HN Orange
            LinearGradient(
                colors: [
                    Color(red: 1.0, green: 0.4, blue: 0.0),  // #FF6600
                    Color(red: 0.9, green: 0.3, blue: 0.0)   // Darker orange
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            // White "Y" letter (Hacker News style) with news/summary twist
            VStack(spacing: 0) {
                // The Y shape
                HStack(spacing: 0) {
                    // Left arm of Y
                    Rectangle()
                        .frame(width: 180, height: 80)
                        .rotationEffect(.degrees(-30), anchor: .bottomTrailing)
                        .offset(x: 40, y: 60)

                    // Right arm of Y
                    Rectangle()
                        .frame(width: 180, height: 80)
                        .rotationEffect(.degrees(30), anchor: .bottomLeading)
                        .offset(x: -40, y: 60)
                }

                // Stem of Y
                Rectangle()
                    .frame(width: 80, height: 280)
                    .offset(y: -40)
            }
            .foregroundColor(.white)
            .offset(y: -20)

            // Small sparkle/summary indicator (bottom right)
            Image(systemName: "sparkles")
                .font(.system(size: 120, weight: .bold))
                .foregroundColor(.white.opacity(0.9))
                .offset(x: 280, y: 280)
        }
        .frame(width: 1024, height: 1024)
        .clipShape(RoundedRectangle(cornerRadius: 220))
    }
}

/// Simplified cleaner version
struct AppIconSimpleView: View {
    var body: some View {
        ZStack {
            // Solid HN Orange background
            Color(red: 1.0, green: 0.4, blue: 0.0)  // #FF6600

            // Clean white "Y"
            Text("Y")
                .font(.system(size: 680, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .offset(y: -30)

            // Subtle sparkle for "AI/Summary" hint
            Image(systemName: "sparkle")
                .font(.system(size: 100, weight: .semibold))
                .foregroundColor(.white.opacity(0.85))
                .offset(x: 300, y: -320)
        }
        .frame(width: 1024, height: 1024)
        .clipShape(RoundedRectangle(cornerRadius: 220))
    }
}

/// Even simpler - just Y with reading lines
struct AppIconMinimalView: View {
    var body: some View {
        ZStack {
            // HN Orange
            Color(red: 1.0, green: 0.4, blue: 0.0)

            VStack(spacing: 40) {
                // Y
                Text("Y")
                    .font(.system(size: 520, weight: .bold, design: .default))
                    .foregroundColor(.white)

                // Three lines representing "summary/reading"
                VStack(spacing: 24) {
                    RoundedRectangle(cornerRadius: 8)
                        .frame(width: 400, height: 28)
                    RoundedRectangle(cornerRadius: 8)
                        .frame(width: 320, height: 28)
                    RoundedRectangle(cornerRadius: 8)
                        .frame(width: 240, height: 28)
                }
                .foregroundColor(.white.opacity(0.7))
            }
            .offset(y: -40)
        }
        .frame(width: 1024, height: 1024)
        .clipShape(RoundedRectangle(cornerRadius: 220))
    }
}

// MARK: - Previews
#Preview("Icon - With Sparkle") {
    AppIconSimpleView()
        .frame(width: 512, height: 512)
        .previewLayout(.sizeThatFits)
}

#Preview("Icon - With Lines") {
    AppIconMinimalView()
        .frame(width: 512, height: 512)
        .previewLayout(.sizeThatFits)
}

#Preview("Icon - All Sizes") {
    VStack(spacing: 20) {
        HStack(spacing: 20) {
            AppIconSimpleView()
                .frame(width: 180, height: 180)
                .clipShape(RoundedRectangle(cornerRadius: 40))

            AppIconMinimalView()
                .frame(width: 180, height: 180)
                .clipShape(RoundedRectangle(cornerRadius: 40))
        }

        HStack(spacing: 10) {
            AppIconSimpleView()
                .frame(width: 60, height: 60)
                .clipShape(RoundedRectangle(cornerRadius: 13))

            AppIconMinimalView()
                .frame(width: 60, height: 60)
                .clipShape(RoundedRectangle(cornerRadius: 13))
        }
    }
    .padding()
}
