import SwiftUI

// MARK: - Settings View
struct SettingsView: View {
    @EnvironmentObject var progress: ProgressStore

    @AppStorage("fontSize")     private var fontSize     = 1.0
    @AppStorage("highContrast") private var highContrast = false
    @AppStorage("dyslexicFont") private var dyslexicFont = false
    @AppStorage("autoSpeak")    private var autoSpeak    = true
    @AppStorage("childName")    private var childName    = ""

    @State private var showResetAlert = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "#FFF9F0").ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {

                        // ── Accessibility Section ─────────────────
                        SettingsSection(title: "♿ Accessibility", icon: "figure.wave") {
                            VStack(spacing: 14) {
                                // Font Size Slider
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Label("Text Size", systemImage: "textformat.size")
                                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                                        Spacer()
                                        Text(fontSize < 0.9 ? "Small" : fontSize > 1.1 ? "Large" : "Normal")
                                            .font(.system(size: 13, weight: .medium, design: .rounded))
                                            .foregroundColor(.secondary)
                                    }
                                    HStack(spacing: 8) {
                                        Text("A").font(.system(size: 12))
                                        Slider(value: $fontSize, in: 0.8...1.4, step: 0.1)
                                            .tint(Color(hex: "#FF6B35"))
                                            .accessibilityLabel("Text size slider")
                                        Text("A").font(.system(size: 22, weight: .bold))
                                    }
                                    // Preview
                                    Text("APPLE — सेब 🍎")
                                        .font(.system(size: CGFloat(18 * fontSize), weight: .bold, design: .rounded))
                                        .foregroundColor(Color(hex: "#FF6B35"))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 8)
                                        .background(Color(hex: "#FF6B35").opacity(0.08))
                                        .clipShape(RoundedRectangle(cornerRadius: 10))
                                }

                                Divider()

                                // High Contrast
                                ToggleRow(
                                    icon:  "circle.lefthalf.filled",
                                    title: "High Contrast Mode",
                                    sub:   "White text on dark background",
                                    color: Color.indigo,
                                    value: $highContrast
                                )

                                Divider()

                                // Dyslexic Font
                                ToggleRow(
                                    icon:  "textformat",
                                    title: "Dyslexia-Friendly Font",
                                    sub:   "Monospaced, widely-spaced letters",
                                    color: Color(hex: "#8B5CF6"),
                                    value: $dyslexicFont
                                )
                            }
                        }

                        // ── Audio Section ─────────────────────────
                        SettingsSection(title: "🔊 Audio", icon: "speaker.wave.3.fill") {
                            ToggleRow(
                                icon:  "speaker.wave.2.fill",
                                title: "Auto-Read Words",
                                sub:   "Speak each word when card appears",
                                color: Color(hex: "#FF6B35"),
                                value: $autoSpeak
                            )
                        }

                        // ── Progress Section ──────────────────────
                        SettingsSection(title: "📊 My Progress", icon: "chart.bar.fill") {
                            VStack(spacing: 14) {
                                HStack(spacing: 0) {
                                    StatCell(value: "\(progress.learnedWords.count)", label: "Words\nLearned", color: .green)
                                    Divider().frame(height: 50)
                                    StatCell(value: "\(progress.correctAnswers)", label: "Correct\nAnswers", color: .orange)
                                    Divider().frame(height: 50)
                                    StatCell(value: String(format: "%.0f%%", progress.accuracy), label: "Quiz\nAccuracy", color: .blue)
                                }

                                Button {
                                    showResetAlert = true
                                } label: {
                                    Label("Reset Progress", systemImage: "arrow.counterclockwise")
                                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                                        .foregroundColor(.red)
                                        .padding(.horizontal, 20).padding(.vertical, 10)
                                        .background(Color.red.opacity(0.08))
                                        .clipShape(Capsule())
                                }
                                .accessibilityLabel("Reset all progress")
                            }
                        }

                        // ── About Section ─────────────────────────
                        SettingsSection(title: "ℹ️ About", icon: "info.circle.fill") {
                            VStack(spacing: 10) {
                                AboutRow(key: "App", val: "SaathiLearn")
                                AboutRow(key: "Version", val: "1.0")
                                AboutRow(key: "Words", val: "\(LearningData.allWords.count) in 5 categories")
                                AboutRow(key: "Works offline", val: "✅ Yes — 100%")
                                AboutRow(key: "Built with", val: "SwiftUI + AVFoundation")
                                Divider()
                                Text("SaathiLearn was built for children with learning disabilities, especially in rural India where specialist teachers are unavailable. Every child deserves to learn. 🌍")
                                    .font(.system(size: 12, weight: .regular, design: .rounded))
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                                    .padding(.top, 4)
                            }
                        }

                        Text("Made with ❤️ for Swift Student Challenge 2026")
                            .font(.system(size: 11, design: .rounded))
                            .foregroundColor(.secondary)
                            .padding(.bottom, 20)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .alert("Reset Progress?", isPresented: $showResetAlert) {
                Button("Reset", role: .destructive) {
                    progress.learnedWords    = []
                    progress.correctAnswers  = 0
                    progress.totalAttempts   = 0
                    HapticManager.warning()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will clear all your learned words and quiz scores.")
            }
        }
    }
}

// MARK: - Settings Section Card
struct SettingsSection<Content: View>: View {
    let title: String
    let icon:  String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundColor(.secondary)
                .padding(.leading, 4)

            VStack(alignment: .leading, spacing: 12) {
                content()
            }
            .padding(16)
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 3)
        }
    }
}

// MARK: - Toggle Row
struct ToggleRow: View {
    let icon:  String
    let title: String
    let sub:   String
    let color: Color
    @Binding var value: Bool

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(color)
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                Text(sub)
                    .font(.system(size: 12, design: .rounded))
                    .foregroundColor(.secondary)
            }
            Spacer()
            Toggle("", isOn: $value)
                .labelsHidden()
                .tint(color)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title). \(sub). Currently \(value ? "on" : "off")")
    }
}

// MARK: - Stat Cell
struct StatCell: View {
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 22, weight: .black, design: .rounded))
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - About Row
struct AboutRow: View {
    let key: String
    let val: String

    var body: some View {
        HStack {
            Text(key)
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundColor(.secondary)
            Spacer()
            Text(val)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
        }
    }
}
