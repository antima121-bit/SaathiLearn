import SwiftUI

// MARK: - Main Tab Navigation
struct ContentView: View {
    @EnvironmentObject var progress: ProgressStore
    @AppStorage("selectedTab") private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)
                .accessibilityLabel("Home tab")

            LearnView()
                .tabItem {
                    Label("Learn", systemImage: "book.fill")
                }
                .tag(1)
                .accessibilityLabel("Learn tab - explore new words")

            PracticeView()
                .tabItem {
                    Label("Practice", systemImage: "star.fill")
                }
                .tag(2)
                .accessibilityLabel("Practice tab - quiz yourself")

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(3)
                .accessibilityLabel("Settings tab")
        }
        .tint(Color("AccentOrange"))
        .onAppear {
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = .systemBackground
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}
