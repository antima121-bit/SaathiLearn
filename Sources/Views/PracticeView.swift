import SwiftUI

struct PracticeView: View {
    @EnvironmentObject var progress: ProgressStore
    @EnvironmentObject var speech: SpeechManager
    @AppStorage("fontSize")     private var fontSize     = 1.0
    @AppStorage("highContrast") private var highContrast = false

    @State private var currentWord: Word     = LearningData.allWords.randomElement()!
    @State private var options: [Word]       = []
    @State private var selectedAnswer: Word? = nil
    @State private var showResult            = false
    @State private var isCorrect             = false
    @State private var score                 = 0
    @State private var round                 = 0
    @State private var showConfetti          = false
    @State private var shakeAmount: CGFloat  = 0

    private let totalRounds = 10

    var body: some View {
        NavigationStack {
            ZStack {
                (highContrast ? Color.black : Color(hex: "#F0FFF4")).ignoresSafeArea()

                if round >= totalRounds {
                    ResultsView(score: score, total: totalRounds) { round = 0; score = 0; loadQuestion() }
                } else {
                    ScrollView {
                        VStack(spacing: 20) {
                            // Score + Round
                            HStack {
                                Label("\(score) / \(round)", systemImage: "star.fill")
                                    .font(.system(size: 15, weight: .black, design: .rounded))
                                    .foregroundColor(.yellow)
                                    .padding(.horizontal, 14).padding(.vertical, 8)
                                    .background(Color.yellow.opacity(0.15)).clipShape(Capsule())
                                Spacer()
                                Text("Q \(round + 1) of \(totalRounds)")
                                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal, 12).padding(.vertical, 7)
                                    .background(Color.secondary.opacity(0.1)).clipShape(Capsule())
                            }
                            .padding(.horizontal, 24)

                            // Emoji question card
                            VStack(spacing: 10) {
                                Text(currentWord.emoji).font(.system(size: 110))
                                Button {
                                    speech.speakWord(currentWord)
                                } label: {
                                    Label("Hear it", systemImage: "speaker.wave.2.fill")
                                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                                        .foregroundColor(Color(hex: "#FF6B35"))
                                        .padding(.horizontal, 16).padding(.vertical, 8)
                                        .background(Color(hex: "#FF6B35").opacity(0.12))
                                        .clipShape(Capsule())
                                }
                                .accessibilityLabel("Hear pronunciation")
                            }
                            .frame(maxWidth: .infinity)
                            .padding(24)
                            .background(highContrast ? Color(hex: "#1A1A2E") : .white)
                            .clipShape(RoundedRectangle(cornerRadius: 28))
                            .shadow(color: .black.opacity(0.08), radius: 16, x: 0, y: 6)
                            .padding(.horizontal, 24)
                            .id(currentWord.id)
                            .transition(.scale.combined(with: .opacity))

                            Text("Which word is this?")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                                .foregroundColor(highContrast ? .white : Color(hex: "#1A1A2E"))

                            // Answers
                            VStack(spacing: 12) {
                                ForEach(options) { option in
                                    AnswerBtn(
                                        word: option,
                                        selected: selectedAnswer,
                                        correct: currentWord,
                                        showResult: showResult,
                                        fontSize: fontSize,
                                        highContrast: highContrast
                                    ) {
                                        guard !showResult else { return }
                                        selectedAnswer = option
                                        isCorrect = option.id == currentWord.id
                                        showResult = true
                                        progress.recordAnswer(correct: isCorrect)
                                        if isCorrect {
                                            score += 1
                                            HapticManager.success()
                                            showConfetti = true
                                            speech.speak("Correct! Well done!")
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) { showConfetti = false }
                                        } else {
                                            HapticManager.error()
                                            withAnimation(.easeInOut(duration: 0.07).repeatCount(4, autoreverses: true)) {
                                                shakeAmount = 8
                                            }
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { shakeAmount = 0 }
                                            speech.speak("The answer is \(currentWord.english)", rate: 0.45)
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, 24)
                            .offset(x: shakeAmount)

                            // Next button
                            if showResult {
                                Button {
                                    round += 1
                                    if round < totalRounds {
                                        withAnimation { loadQuestion() }
                                    }
                                } label: {
                                    HStack {
                                        Text(round + 1 < totalRounds ? "Next Question" : "See Results")
                                            .font(.system(size: 17, weight: .bold, design: .rounded))
                                        Image(systemName: "arrow.right")
                                    }
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 32).padding(.vertical, 14)
                                    .background(LinearGradient(colors: [Color(hex: "#8B5CF6"), Color(hex: "#A78BFA")],
                                                               startPoint: .leading, endPoint: .trailing))
                                    .clipShape(Capsule())
                                    .shadow(color: Color(hex: "#8B5CF6").opacity(0.4), radius: 10, x: 0, y: 4)
                                }
                                .transition(.scale.combined(with: .opacity))
                                .accessibilityLabel(round + 1 < totalRounds ? "Next Question" : "See Results")
                            }
                        }
                        .padding(.vertical, 16)
                    }
                }

                if showConfetti { ConfettiView().allowsHitTesting(false) }
            }
            .navigationTitle("Practice")
            .navigationBarTitleDisplayMode(.inline)
        }
        .onAppear { loadQuestion() }
    }

    private func loadQuestion() {
        currentWord = LearningData.allWords.randomElement()!
        options = LearningData.randomOptions(for: currentWord)
        selectedAnswer = nil
        showResult = false
    }
}

// MARK: - Answer Button
struct AnswerBtn: View {
    let word: Word
    let selected: Word?
    let correct: Word
    let showResult: Bool
    let fontSize: Double
    let highContrast: Bool
    let onTap: () -> Void

    private var isSelected: Bool { selected?.id == word.id }
    private var isCorrect:  Bool { word.id == correct.id }

    private var bgColor: Color {
        guard showResult else { return highContrast ? Color(hex: "#1A1A2E") : .white }
        if isCorrect  { return .green.opacity(0.18) }
        if isSelected { return .red.opacity(0.15) }
        return highContrast ? Color(hex: "#1A1A2E") : .white
    }

    var body: some View {
        Button(action: onTap) {
            HStack {
                Text(word.english)
                    .font(.system(size: CGFloat(18 * fontSize), weight: .bold, design: .rounded))
                    .foregroundColor(
                        showResult && isCorrect ? .green :
                        showResult && isSelected ? .red :
                        highContrast ? .white : Color(hex: "#1A1A2E")
                    )
                Spacer()
                if showResult && isCorrect {
                    Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
                        .transition(.scale)
                } else if showResult && isSelected {
                    Image(systemName: "xmark.circle.fill").foregroundColor(.red)
                        .transition(.scale)
                }
            }
            .padding(.horizontal, 20).padding(.vertical, 16)
            .background(bgColor)
            .overlay(RoundedRectangle(cornerRadius: 16)
                .stroke(showResult && isCorrect ? Color.green :
                        showResult && isSelected ? Color.red : Color.gray.opacity(0.2),
                        lineWidth: showResult ? 2 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
            .animation(.spring(response: 0.3), value: showResult)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Answer: \(word.english)")
    }
}

// MARK: - Results View
struct ResultsView: View {
    let score: Int
    let total: Int
    let onRestart: () -> Void
    @State private var appear = false

    private var pct: Double { Double(score) / Double(total) * 100 }
    private var emoji: String { pct >= 80 ? "🏆" : pct >= 50 ? "⭐" : "💪" }
    private var msg: String {
        pct >= 80 ? "Amazing! You're a star!" :
        pct >= 50 ? "Good job! Keep going!" : "Don't give up! Try again!"
    }

    var body: some View {
        VStack(spacing: 24) {
            Text(emoji).font(.system(size: 90))
                .scaleEffect(appear ? 1 : 0.4)
                .animation(.spring(response: 0.6, dampingFraction: 0.5), value: appear)
            Text("Quiz Complete!")
                .font(.system(size: 28, weight: .black, design: .rounded))
            Text("\(score) / \(total) Correct")
                .font(.system(size: 48, weight: .black, design: .rounded))
                .foregroundStyle(LinearGradient(colors: [Color(hex: "#FF6B35"), Color(hex: "#FF9F1C")],
                                                startPoint: .leading, endPoint: .trailing))
            Text(msg)
                .font(.system(size: 17, weight: .medium, design: .rounded))
                .foregroundColor(.secondary).multilineTextAlignment(.center)
            Button(action: onRestart) {
                Label("Play Again!", systemImage: "arrow.clockwise")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 36).padding(.vertical, 16)
                    .background(LinearGradient(colors: [Color(hex: "#FF6B35"), Color(hex: "#FF9F1C")],
                                               startPoint: .leading, endPoint: .trailing))
                    .clipShape(Capsule())
                    .shadow(color: Color(hex: "#FF6B35").opacity(0.4), radius: 12, x: 0, y: 5)
            }
            .accessibilityLabel("Play quiz again")
        }
        .padding(30)
        .onAppear { appear = true }
    }
}

// MARK: - Confetti
struct ConfettiView: View {
    private let emojis = ["🎉","⭐","🌟","🎊","✨","🏆","🎈","🥳"]
    @State private var items: [(id: UUID, emoji: String, x: CGFloat, y: CGFloat, opacity: Double, rot: Double)] =
        (0..<25).map { _ in
            (UUID(), ["🎉","⭐","🌟","🎊","✨","🏆","🎈","🥳"].randomElement()!,
             CGFloat.random(in: 30...350), CGFloat.random(in: 50...250), 1.0, Double.random(in: 0...180))
        }

    var body: some View {
        ZStack {
            ForEach(items, id: \.id) { item in
                Text(item.emoji).font(.system(size: 28))
                    .position(x: item.x, y: item.y)
                    .opacity(item.opacity)
                    .rotationEffect(.degrees(item.rot))
            }
        }
        .onAppear {
            for i in items.indices {
                withAnimation(Animation.easeOut(duration: Double.random(in: 1.2...2.0)).delay(Double.random(in: 0...0.4))) {
                    items[i].y += CGFloat.random(in: 200...400)
                    items[i].opacity = 0
                    items[i].rot += Double.random(in: 90...360)
                }
            }
        }
    }
}
