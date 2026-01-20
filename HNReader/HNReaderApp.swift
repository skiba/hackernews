import SwiftUI
import SwiftData

@main
struct HNReaderApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: CachedSummary.self)

        #if os(macOS)
        Settings {
            SettingsView()
        }
        #endif
    }
}

// MARK: - macOS Settings View
#if os(macOS)
struct SettingsView: View {
    @AppStorage("defaultStoryCount") private var storyCount = 30
    @AppStorage("autoSummarize") private var autoSummarize = true

    var body: some View {
        Form {
            Section("Feed") {
                Picker("Number of stories", selection: $storyCount) {
                    Text("10").tag(10)
                    Text("20").tag(20)
                    Text("30").tag(30)
                    Text("50").tag(50)
                }
            }

            Section("AI Summary") {
                Toggle("Auto-summarize articles", isOn: $autoSummarize)
            }
        }
        .padding()
        .frame(width: 350)
    }
}
#endif
