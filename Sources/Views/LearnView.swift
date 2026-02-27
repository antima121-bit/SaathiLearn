import SwiftUI

// MARK: - Learn View
struct LearnView: View {
    @EnvironmentObject var progress: ProgressStore
    @EnvironmentObject var speech: SpeechManager
    @AppStorage("fontSize")      private var fontSize      = 1.0   // 0.8, 1.0, 1.2
    @AppStorage("highContrast")  private var highContrast  = false
    @AppStorage("dyslexicFont")  private var dyslexicFont  = false

    @State private var selectedCategory: Word.Category = .animals
    @State private var currentIndex  = 0
    @State private var isFlipped     = false
    @State private var cardOffset: CGFloat = 0
    @State private var showLetters   = false
    @State private var letterScale   = false
    @State private var showHindi     = false

    private var words: [Word] { LearningData.words(for: selectedCategory) }
    private var current: Word { words[currentIndex] }

    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                (highContrast ? Color.black : Color(hex: "#F8F4FF"))
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Category Selector
                    CategoryScroller(selected: $selectedCategory) { _ in
                        currentIndex = 0
                        isFlipped    = false
                        showLetters  = false
                        showHindi    = false
                        HapticManager.selection()
                    }
                    .padding(.vertical, 12)

                    // Progress indicator
                    ProgressDots(total: words.count, current: currentIndex)
                        .padding(.bottom, 8)

                    Spacer()

                    // Word Card
                    WordCard(
                        word: current,
                        isFlipped: isFlipped,
                        showLetters: showLetters,
                        showHindi: showHindi,
                        highContrast: highContrast,
                        dyslexicFont: dyslexicFont,
                        fontSize: fontSize,
                        isLearned: progress.learnedWords.contains(current.id)
                    ) {
                        withAnimation(.spring(response: 0.5)) { isFlipped.toggle() }
                        HapticManager.impact(.light)
                    } onHear: {
                        speech.speakWord(current)
                        HapticManager.impact(.soft)
                    } onHindi: {
                        withAnimation { showHindi.toggle() }
                        if showHindi { speech.speakHindi(current.hindi) }
                    } onSpell: {
                        withAnimation { showLetters.toggle() }
                        if showLetters { spellWord() }
                    }

                    Spacer()

                    // Navigation Buttons
                    NavigationRow(
                        canGoBack: currentIndex > 0,
                        canGoForward: currentIndex < words.count - 1,
                        isLearned: progress.learnedWords.contains(current.id)
                    ) {
                        previous()
                    } onNext: {
                        next()
                    } onMark: {
                        progress.markLearned(current)
                        HapticManager.success()
                        speech.speak("Great job! Word learned!", language: "en-US")
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 20)
                }
            }
            .navigationTitle("Learn")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func spellWord() {
        let letters = current.english.map { String($0) }
        for (i, letter) in letters.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.5) {
                speech.spelLetter(letter)
            }
        }
    }

    private func next() {
        guard currentIndex < words.count - 1 else { return }
        withAnimation(.easeOut(duration: 0.2)) { cardOffset = -UIScreen.main.bounds.width }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            currentIndex += 1
            isFlipped = false; showLetters = false; showHindi = false
            cardOffset = UIScreen.main.bounds.width
            withAnimation(.spring(response: 0.4)) { cardOffset = 0 }
        }
        HapticManager.impact(.light)
    }

    private func previous() {
        guard currentIndex > 0 else { return }
        withAnimation(.easeOut(duration: 0.2)) { cardOffset = UIScreen.main.bounds.width }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            currentIndex -= 1
            isFlipped = false; showLetters = false; showHindi = false
            cardOffset = -UIScreen.main.bounds.width
            withAnimation(.spring(response: 0.4)) { cardOffset = 0 }
        }
        HapticManager.impact(.light)
    }
}

// MARK: - Word Card
struct WordCard: View {
    let word: Word
    let isFlipped: Bool
    let showLetters: Bool
    let showHindi: Bool
    let highContrast: Bool
    let dyslexicFont: Bool
    let fontSize: Double
    let isLearned: Bool
    let onTap: () -> Void
    let onHear: () -> Void
    let onHindi: () -> Void
    let onSpell: () -> Void

    private var bgColor: Color {
        highContrast ? Color(hex: "#1A1A2E") : .white
    }
    private var textColor: Color {
        highContrast ? .white : Color(hex: "#1A1A2E")
    }

    var body: some View {
        ZStack {
            // Back face (Hindi)
            VStack(spacing: 16) {
                Text(word.emoji)
                    .font(.system(size: 100))
                Text(word.hindi)
                    .font(.system(size: CGFloat(40 * fontSize), weight: .black, design: .rounded))
                    .foregroundColor(textColor)
                Text("Hindi Translation")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(30)
            .background(bgColor)
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .shadow(color: .purple.opacity(0.2), radius: 20, x: 0, y: 8)
            .rotation3DEffect(.degrees(isFlipped ? 0 : 90), axis: (0, 1, 0))
            .opacity(isFlipped ? 1 : 0)

            // Front face (English)
            VStack(spacing: 16) {
                // Learned badge
                if isLearned {
                    HStack {
                        Spacer()
                        Label("Learned!", systemImage: "checkmark.seal.fill")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(.green)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Color.green.opacity(0.15))
                            .clipShape(Capsule())
                    }
                    .padding(.top, -10)
                }

                Text(word.emoji)
                    .font(.system(size: 100))
                    .scaleEffect(1.0)
                    .animation(.spring(response: 0.4), value: word.emoji)
                    .accessibilityLabel(word.english)

                // Spelled letters
                if showLetters {
                    HStack(spacing: 6) {
                        ForEach(Array(word.english.enumerated()), id: \.offset) { _, letter in
                            Text(String(letter))
                                .font(.system(size: CGFloat(26 * fontSize), weight: .black, design: dyslexicFont ? .monospaced : .rounded))
                                .foregroundColor(textColor)
                                .frame(width: 36, height: 44)
                                .background(Color(hex: "#FF6B35").opacity(0.12))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                    }
                    .transition(.scale.combined(with: .opacity))
                } else {
                    Text(word.english)
                        .font(.system(size: CGFloat(36 * fontSize), weight: .black,
                                      design: dyslexicFont ? .monospaced : .rounded))
                        .foregroundColor(textColor)
                        .tracking(dyslexicFont ? 4 : 1)
                        .minimumScaleFactor(0.6)
                }

                // Hindi below
                if showHindi {
                    Text(word.hindi)
                        .font(.system(size: CGFloat(22 * fontSize), weight: .semibold, design: .rounded))
                        .foregroundColor(Color(hex: "#FF6B35"))
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                }

                // Action buttons row
                HStack(spacing: 12) {
                    CardActionBtn(icon: "speaker.wave.3.fill", label: "Hear",    color: Color(hex: "#FF6B35"), action: onHear)
                    CardActionBtn(icon: "character.cursor.ibeam", label: "Spell", color: Color(hex: "#8B5CF6"), action: onSpell)
                    CardActionBtn(icon: "globe.asia.australia.fill", label: "Hindi", color: Color(hex: "#10B981"), action: onHindi)
                }
                .padding(.top, 4)
            }
            .frame(maxWidth: .infinity)
            .padding(24)
            .background(bgColor)
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .shadow(color: .black.opacity(0.1), radius: 20, x: 0, y: 8)
            .rotation3DEffect(.degrees(isFlipped ? -90 : 0), axis: (0, 1, 0))
            .opacity(isFlipped ? 0 : 1)
        }
        .onTapGesture(perform: onTap)
        .padding(.horizontal, 24)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Word card: \(word.english). Emoji: \(word.emoji). Double tap to flip.")
    }
}

// MARK: - Card Action Button
struct CardActionBtn: View {
    let icon: String
    let label: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(color)
                Text(label)
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .foregroundColor(color)
            }
            .frame(width: 70, height: 56)
            .background(color.opacity(0.12))
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .accessibilityLabel(label)
    }
}

// MARK: - Category Scroller
struct CategoryScroller: View {
    @Binding var selected: Word.Category
    let onChange: (Word.Category) -> Void
    private let colors: [Word.Category: Color] = [
        .animals: .orange, .fruits: .green,
        .colors: .purple,  .shapes: .blue, .numbers: .red
    ]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(Word.Category.allCases, id: \.self) { cat in
                    Button {
                        selected = cat
                        onChange(cat)
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: cat.icon)
                                .font(.system(size: 13, weight: .semibold))
                            Text(cat.rawValue)
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(selected == cat
                            ? (colors[cat] ?? .orange)
                            : (colors[cat] ?? .orange).opacity(0.12))
                        .foregroundColor(selected == cat ? .white : (colors[cat] ?? .orange))
                        .clipShape(Capsule())
                        .scaleEffect(selected == cat ? 1.05 : 1.0)
                        .animation(.spring(response: 0.3), value: selected)
                    }
                    .accessibilityLabel("\(cat.rawValue) category\(selected == cat ? ", selected" : "")")
                }
            }
            .padding(.horizontal, 16)
        }
    }
}

// MARK: - Navigation Row
struct NavigationRow: View {
    let canGoBack: Bool
    let canGoForward: Bool
    let isLearned: Bool
    let onPrev: () -> Void
    let onNext: () -> Void
    let onMark: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onPrev) {
                Image(systemName: "arrow.left")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(canGoBack ? Color(hex: "#FF6B35") : .gray.opacity(0.4))
                    .frame(width: 52, height: 52)
                    .background(canGoBack ? Color(hex: "#FF6B35").opacity(0.12) : Color.gray.opacity(0.08))
                    .clipShape(Circle())
            }
            .disabled(!canGoBack)
            .accessibilityLabel("Previous word")

            Spacer()

            Button(action: onMark) {
                Label(isLearned ? "Learned!" : "Mark Learned",
                      systemImage: isLearned ? "checkmark.seal.fill" : "seal")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(isLearned ? .green : Color(hex: "#FF6B35"))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(isLearned ? Color.green.opacity(0.12) : Color(hex: "#FF6B35").opacity(0.12))
                    .clipShape(Capsule())
            }
            .accessibilityLabel(isLearned ? "Word already marked as learned" : "Mark this word as learned")

            Spacer()

            Button(action: onNext) {
                Image(systemName: "arrow.right")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(canGoForward ? Color(hex: "#FF6B35") : .gray.opacity(0.4))
                    .frame(width: 52, height: 52)
                    .background(canGoForward ? Color(hex: "#FF6B35").opacity(0.12) : Color.gray.opacity(0.08))
                    .clipShape(Circle())
            }
            .disabled(!canGoForward)
            .accessibilityLabel("Next word")
        }
    }
}

// MARK: - Progress Dots
struct ProgressDots: View {
    let total: Int
    let current: Int

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(0..<total, id: \.self) { i in
                    Circle()
                        .fill(i == current ? Color(hex: "#FF6B35") : Color.gray.opacity(0.25))
                        .frame(width: i == current ? 10 : 7, height: i == current ? 10 : 7)
                        .animation(.spring(response: 0.3), value: current)
                }
            }
            .padding(.horizontal, 20)
        }
    }
}
