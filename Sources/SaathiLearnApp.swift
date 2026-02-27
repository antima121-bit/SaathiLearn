import SwiftUI

// MARK: - App Entry Point
@main
struct SaathiLearnApp: App {
    @StateObject private var progress = ProgressStore()
    @StateObject private var speech = SpeechManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(progress)
                .environmentObject(speech)
                .preferredColorScheme(.light)
        }
    }
}
