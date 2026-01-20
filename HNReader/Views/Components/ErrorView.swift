import SwiftUI

/// Friendly error view with retry option
struct ErrorView: View {
    let error: Error
    let retryAction: () async -> Void

    @State private var isRetrying = false

    var body: some View {
        VStack(spacing: 20) {
            // Error icon
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 60))
                .foregroundStyle(Constants.Colors.hnOrange)

            // Error message
            VStack(spacing: 8) {
                Text("Oops!")
                    .font(.title2)
                    .fontWeight(.bold)

                Text(errorMessage)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            // Retry button
            Button {
                Task {
                    isRetrying = true
                    await retryAction()
                    isRetrying = false
                }
            } label: {
                HStack(spacing: 8) {
                    if isRetrying {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .tint(.white)
                    } else {
                        Image(systemName: "arrow.clockwise")
                    }
                    Text(isRetrying ? "Retrying..." : "Try Again")
                }
                .font(.headline)
                .foregroundStyle(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(Constants.Colors.hnOrange)
                .clipShape(Capsule())
            }
            .disabled(isRetrying)
        }
        .padding()
    }

    private var errorMessage: String {
        if let hnError = error as? HNError {
            return hnError.localizedDescription
        }

        if let urlError = error as? URLError {
            switch urlError.code {
            case .notConnectedToInternet:
                return "No internet connection. Please check your network and try again."
            case .timedOut:
                return "The request timed out. Please try again."
            default:
                return "A network error occurred. Please try again."
            }
        }

        return "Something went wrong. Please try again."
    }
}

/// Inline error banner for non-critical errors
struct ErrorBanner: View {
    let message: String
    let dismissAction: () -> Void

    var body: some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)

            Text(message)
                .font(.callout)
                .foregroundStyle(.secondary)

            Spacer()

            Button {
                dismissAction()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .padding(.horizontal)
    }
}

// MARK: - Previews
#Preview("Error View") {
    ErrorView(
        error: URLError(.notConnectedToInternet),
        retryAction: {}
    )
}

#Preview("Error Banner") {
    ErrorBanner(
        message: "Failed to load some stories",
        dismissAction: {}
    )
}
