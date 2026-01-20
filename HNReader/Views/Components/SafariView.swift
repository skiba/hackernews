import SwiftUI

#if os(iOS)
import SafariServices

/// A SwiftUI wrapper for SFSafariViewController
struct SafariView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        let config = SFSafariViewController.Configuration()
        config.entersReaderIfAvailable = true
        config.barCollapsingEnabled = true

        let safari = SFSafariViewController(url: url, configuration: config)
        safari.preferredControlTintColor = UIColor(Constants.Colors.hnOrange)
        safari.dismissButtonStyle = .done
        return safari
    }

    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {
        // Don't update - this prevents the loop
    }
}
#endif

#if os(macOS)
import AppKit

/// macOS: Opens URL in default browser
struct SafariView: View {
    let url: URL

    var body: some View {
        Color.clear
            .onAppear {
                NSWorkspace.shared.open(url)
            }
    }
}
#endif

/// Wrapper to make URL identifiable for sheet presentation
struct IdentifiableURL: Identifiable, Equatable {
    let id: String  // Use URL string as stable ID
    let url: URL

    init(url: URL) {
        self.id = url.absoluteString
        self.url = url
    }

    static func == (lhs: IdentifiableURL, rhs: IdentifiableURL) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Safari Sheet Modifier
extension View {
    /// Presents a Safari sheet when the binding URL is non-nil
    func safariSheet(url: Binding<URL?>) -> some View {
        self.sheet(item: Binding(
            get: { url.wrappedValue.map { IdentifiableURL(url: $0) } },
            set: { newValue in
                if newValue == nil {
                    url.wrappedValue = nil
                }
            }
        )) { identifiableURL in
            #if os(iOS)
            SafariView(url: identifiableURL.url)
                .ignoresSafeArea()
            #else
            Color.clear
                .onAppear {
                    NSWorkspace.shared.open(identifiableURL.url)
                    url.wrappedValue = nil
                }
            #endif
        }
    }
}
