import SwiftUI

// MARK: - Home View
struct HomeView: View {
    @EnvironmentObject var progress: ProgressStore
    @AppStorage("selectedTab") private var selectedTab = 0
    @AppStorage("childName") private var childName = ""

    @State private var animateLogo    = false
    @State private var animateCards   = false
    @State private var showNameSheet  = false
    @State private var tempName       = ""

    // Floating emoji particles
    private let particles = ["🌟", "📚", "🎨", "🎵", "🌈", "💡", "🦋", "🌸"]

    var body: some View {
        ZStack {
            // Gradient background
            LinearGradient(
                colors: [Color(hex: "#FFF9F0"), Color(hex: "#FFF0DC")],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            // Floating particles (decorative)
            ForEach(0..<8, id: \.self) { i in
                Text(particles[i])
                    .font(.system(size: CGFloat.random(in: 20...40)))
                    .position(
                        x: CGFloat([80, 310, 60, 340, 130, 280, 50, 360][i]),
                        y: CGFloat([120, 90, 300, 250, 460, 420, 580, 550][i])
                    )
                    .opacity(animateCards ? 0.35 : 0.15)
                    .animation(
                        Animation.easeInOut(duration: Double(i) * 0.3 + 1.5)
                            .repeatForever(autoreverses: true),
                        value: animateCards
                    )
            }

            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // ── Header ──────────────────────────────
                    VStack(spacing: 6) {
                        Text("🌟")
                            .font(.system(size: 70))
                            .scaleEffect(animateLogo ? 1.0 : 0.6)
                            .animation(.spring(response: 0.6, dampingFraction: 0.5), value: animateLogo)

                        Text("SaathiLearn")
                            .font(.system(size: 34, weight: .black, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(colors: [Color(hex: "#FF6B35"), Color(hex: "#FF9F1C")],
                                               startPoint: .leading, endPoint: .trailing)
                            )
                            .scaleEffect(animateLogo ? 1.0 : 0.8)
                            .animation(.spring(response: 0.7, dampingFraction: 0.6).delay(0.1), value: animateLogo)

                        Text("साथी के साथ सीखो")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(.secondary)
                            .opacity(animateLogo ? 1 : 0)
                            .animation(.easeIn(duration: 0.5).delay(0.3), value: animateLogo)

                        // Greeting
                        if !childName.isEmpty {
                            Text("Welcome back, \(childName)! 👋")
                                .font(.system(size: 15, weight: .semibold, design: .rounded))
                                .foregroundColor(Color(hex: "#FF6B35"))
                                .padding(.top, 4)
                        }
                    }
                    .padding(.top, 40)

                    // ── Progress Card ────────────────────────
                    ProgressCard(progress: progress)
                        .padding(.horizontal, 20)
                        .offset(y: animateCards ? 0 : 30)
                        .opacity(animateCards ? 1 : 0)
                        .animation(.spring(response: 0.6).delay(0.2), value: animateCards)

                    // ── Action Buttons ───────────────────────
                    VStack(spacing: 16) {
                        ActionButton(
                            title: "Start Learning",
                            subtitle: "Explore new words",
                            icon: "book.fill",
                            color1: Color(hex: "#FF6B35"),
                            color2: Color(hex: "#FF9F1C")
                        ) {
                            HapticManager.impact(.medium)
                            selectedTab = 1
                        }
                        .offset(y: animateCards ? 0 : 40)
                        .opacity(animateCards ? 1 : 0)
                        .animation(.spring(response: 0.6).delay(0.3), value: animateCards)

                        ActionButton(
                            title: "Practice Quiz",
                            subtitle: "Test your memory",
                            icon: "star.fill",
                            color1: Color(hex: "#8B5CF6"),
                            color2: Color(hex: "#A78BFA")
                        ) {
                            HapticManager.impact(.medium)
                            selectedTab = 2
                        }
                        .offset(y: animateCards ? 0 : 40)
                        .opacity(animateCards ? 1 : 0)
                        .animation(.spring(response: 0.6).delay(0.4), value: animateCards)
                    }
                    .padding(.horizontal, 20)

                    // ── Category Pills ──────────────────────
                    CategoryPillsRow()
                        .padding(.horizontal, 20)
                        .offset(y: animateCards ? 0 : 40)
                        .opacity(animateCards ? 1 : 0)
                        .animation(.spring(response: 0.6).delay(0.5), value: animateCards)

                    // ── Name Setup ───────────────────────────
                    Button {
                        tempName = childName
                        showNameSheet = true
                    } label: {
                        Label(childName.isEmpty ? "Set Your Name" : "Change Name",
                              systemImage: "person.circle.fill")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(.secondary)
                    }
                    .padding(.bottom, 30)
                }
            }
        }
        .sheet(isPresented: $showNameSheet) {
            NameSheet(name: $childName, temp: $tempName, isPresented: $showNameSheet)
        }
        .onAppear {
            animateLogo  = true
            animateCards = true
        }
    }
}

// MARK: - Progress Card
struct ProgressCard: View {
    @ObservedObject var progress: ProgressStore

    var body: some View {
        HStack(spacing: 0) {
            StatItem(value: "\(progress.learnedWords.count)", label: "Learned", icon: "checkmark.seal.fill", color: .green)
            Divider().frame(height: 50)
            StatItem(value: "\(progress.correctAnswers)", label: "Correct", icon: "star.fill", color: .orange)
            Divider().frame(height: 50)
            StatItem(value: String(format: "%.0f%%", progress.accuracy), label: "Accuracy", icon: "chart.line.uptrend.xyaxis", color: .blue)
        }
        .padding(.vertical, 16)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Progress: \(progress.learnedWords.count) words learned, \(progress.correctAnswers) correct answers, \(String(format: "%.0f", progress.accuracy)) percent accuracy")
    }
}

struct StatItem: View {
    let value: String
    let label: String
    let icon:  String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.system(size: 20))
            Text(value)
                .font(.system(size: 20, weight: .black, design: .rounded))
            Text(label)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Action Button
struct ActionButton: View {
    let title: String
    let subtitle: String
    let icon: String
    let color1: Color
    let color2: Color
    let action: () -> Void

    @State private var pressed = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(.white.opacity(0.25))
                        .frame(width: 52, height: 52)
                    Image(systemName: icon)
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(.white)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    Text(subtitle)
                        .font(.system(size: 13, weight: .regular, design: .rounded))
                        .foregroundColor(.white.opacity(0.85))
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(.white.opacity(0.7))
                    .font(.system(size: 16, weight: .semibold))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
            .background(
                LinearGradient(colors: [color1, color2], startPoint: .leading, endPoint: .trailing)
            )
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .shadow(color: color1.opacity(0.45), radius: 10, x: 0, y: 5)
            .scaleEffect(pressed ? 0.97 : 1.0)
            .animation(.spring(response: 0.3), value: pressed)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(title). \(subtitle)")
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in pressed = true }
                .onEnded   { _ in pressed = false }
        )
    }
}

// MARK: - Category Pills
struct CategoryPillsRow: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Categories")
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundColor(.secondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(Word.Category.allCases, id: \.self) { cat in
                        CategoryPill(category: cat)
                    }
                }
            }
        }
    }
}

struct CategoryPill: View {
    let category: Word.Category
    let colors: [Word.Category: Color] = [
        .animals: .orange, .fruits: .green,
        .colors: .purple,  .shapes: .blue, .numbers: .red
    ]

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: category.icon)
                .font(.system(size: 14))
            Text(category.rawValue)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background((colors[category] ?? .orange).opacity(0.15))
        .foregroundColor(colors[category] ?? .orange)
        .clipShape(Capsule())
    }
}

// MARK: - Name Sheet
struct NameSheet: View {
    @Binding var name: String
    @Binding var temp: String
    @Binding var isPresented: Bool

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Text("👋").font(.system(size: 60))
                Text("What's your name?")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                TextField("Enter your name", text: $temp)
                    .textFieldStyle(.roundedBorder)
                    .font(.system(size: 18, design: .rounded))
                    .padding(.horizontal, 40)
                Spacer()
            }
            .padding(.top, 40)
            .navigationTitle("Your Name")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        name = temp
                        isPresented = false
                    }
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { isPresented = false }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

// MARK: - Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >>  8) & 0xFF) / 255
        let b = Double((int >>  0) & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}
