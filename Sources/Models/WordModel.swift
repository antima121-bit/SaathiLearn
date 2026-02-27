import Foundation

// MARK: - Word Model
struct Word: Identifiable, Equatable {
    let id = UUID()
    let english: String
    let hindi: String
    let emoji: String
    let category: Category

    enum Category: String, CaseIterable {
        case animals   = "Animals"
        case fruits    = "Fruits"
        case colors    = "Colors"
        case shapes    = "Shapes"
        case numbers   = "Numbers"

        var icon: String {
            switch self {
            case .animals:  return "pawprint.fill"
            case .fruits:   return "leaf.fill"
            case .colors:   return "paintpalette.fill"
            case .shapes:   return "square.on.circle.fill"
            case .numbers:  return "123.rectangle.fill"
            }
        }

        var color: String {
            switch self {
            case .animals:  return "orange"
            case .fruits:   return "green"
            case .colors:   return "purple"
            case .shapes:   return "blue"
            case .numbers:  return "red"
            }
        }
    }
}

// MARK: - Learning Data
struct LearningData {
    static let allWords: [Word] = [
        // Animals
        Word(english: "CAT",        hindi: "बिल्ली",    emoji: "🐱", category: .animals),
        Word(english: "DOG",        hindi: "कुत्ता",   emoji: "🐶", category: .animals),
        Word(english: "COW",        hindi: "गाय",       emoji: "🐄", category: .animals),
        Word(english: "ELEPHANT",   hindi: "हाथी",      emoji: "🐘", category: .animals),
        Word(english: "LION",       hindi: "शेर",       emoji: "🦁", category: .animals),
        Word(english: "BIRD",       hindi: "पक्षी",     emoji: "🐦", category: .animals),

        // Fruits
        Word(english: "APPLE",      hindi: "सेब",       emoji: "🍎", category: .fruits),
        Word(english: "MANGO",      hindi: "आम",        emoji: "🥭", category: .fruits),
        Word(english: "BANANA",     hindi: "केला",      emoji: "🍌", category: .fruits),
        Word(english: "GRAPES",     hindi: "अंगूर",     emoji: "🍇", category: .fruits),
        Word(english: "ORANGE",     hindi: "संतरा",     emoji: "🍊", category: .fruits),
        Word(english: "WATERMELON", hindi: "तरबूज",     emoji: "🍉", category: .fruits),

        // Colors
        Word(english: "RED",        hindi: "लाल",       emoji: "🔴", category: .colors),
        Word(english: "BLUE",       hindi: "नीला",      emoji: "🔵", category: .colors),
        Word(english: "GREEN",      hindi: "हरा",       emoji: "🟢", category: .colors),
        Word(english: "YELLOW",     hindi: "पीला",      emoji: "🟡", category: .colors),
        Word(english: "ORANGE",     hindi: "नारंगी",    emoji: "🟠", category: .colors),
        Word(english: "PURPLE",     hindi: "बैंगनी",    emoji: "🟣", category: .colors),

        // Shapes
        Word(english: "CIRCLE",     hindi: "वृत्त",     emoji: "⭕", category: .shapes),
        Word(english: "SQUARE",     hindi: "वर्ग",      emoji: "🟦", category: .shapes),
        Word(english: "STAR",       hindi: "तारा",      emoji: "⭐", category: .shapes),
        Word(english: "HEART",      hindi: "दिल",       emoji: "❤️", category: .shapes),
        Word(english: "TRIANGLE",   hindi: "त्रिभुज",   emoji: "🔺", category: .shapes),
        Word(english: "DIAMOND",    hindi: "हीरा",      emoji: "💎", category: .shapes),

        // Numbers
        Word(english: "ONE",        hindi: "एक",        emoji: "1️⃣", category: .numbers),
        Word(english: "TWO",        hindi: "दो",        emoji: "2️⃣", category: .numbers),
        Word(english: "THREE",      hindi: "तीन",       emoji: "3️⃣", category: .numbers),
        Word(english: "FOUR",       hindi: "चार",       emoji: "4️⃣", category: .numbers),
        Word(english: "FIVE",       hindi: "पाँच",      emoji: "5️⃣", category: .numbers),
        Word(english: "TEN",        hindi: "दस",        emoji: "🔟", category: .numbers),
    ]

    static func words(for category: Word.Category) -> [Word] {
        allWords.filter { $0.category == category }
    }

    static func randomOptions(for word: Word, count: Int = 4) -> [Word] {
        var options = [word]
        let others = allWords.filter { $0.id != word.id }.shuffled()
        options.append(contentsOf: others.prefix(count - 1))
        return options.shuffled()
    }
}

// MARK: - Progress Model
class ProgressStore: ObservableObject {
    @Published var learnedWords: Set<UUID> = []
    @Published var correctAnswers: Int = 0
    @Published var totalAttempts: Int = 0

    var accuracy: Double {
        guard totalAttempts > 0 else { return 0 }
        return Double(correctAnswers) / Double(totalAttempts) * 100
    }

    func markLearned(_ word: Word) {
        learnedWords.insert(word.id)
    }

    func recordAnswer(correct: Bool) {
        totalAttempts += 1
        if correct { correctAnswers += 1 }
    }
}
