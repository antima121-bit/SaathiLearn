# SaathiLearn 🌟
### *Swift Student Challenge 2026 Submission*

> **"Every child deserves to learn — regardless of ability or connectivity."**

SaathiLearn is an offline, multisensory English vocabulary learning app built for children with learning disabilities (dyslexia, ADHD, language processing difficulties), especially in rural communities where internet and specialist teachers are unavailable.

---

## 📱 Screenshots & Features

| Home | Learn | Practice | Settings |
|------|-------|----------|----------|
| 🏠 Animated welcome | 📖 Flip cards | ⭐ 10-round quiz | ⚙️ Accessibility |
| Progress stats | Hear + Spell + Hindi | Confetti on correct | Font size slider |
| Category pills | Mark as learned | Shake on wrong | High contrast mode |
| Personalized name | 3D card flip | Results screen | Dyslexia font |

---

## ✨ Key Features

- **📚 30 Vocabulary Words** across 5 categories (Animals, Fruits, Colors, Shapes, Numbers)
- **🔊 On-Device Audio** — AVSpeechSynthesizer reads words in English AND Hindi (no internet needed)
- **🔠 Letter Spelling** — Tap to reveal each letter individually with audio
- **🌐 Hindi Translation** — Every word shows its Hindi equivalent with pronunciation
- **⭐ 10-Round Quiz** — Practice with animated feedback, confetti celebrations
- **♿ Fully Accessible**:
  - VoiceOver support with meaningful labels
  - Adjustable font sizes (Small / Normal / Large)
  - High Contrast Mode (white on dark)
  - Dyslexia-friendly monospaced font with wide letter spacing
- **📴 100% Offline** — Zero network dependency, works anywhere
- **📦 Tiny Size** — ~17 KB ZIP (limit is 25 MB)

---

## 🛠️ Tech Stack

| Technology | Usage |
|---|---|
| **SwiftUI** | All UI, animations, 3D card flip, spring physics |
| **AVFoundation** | On-device English + Hindi text-to-speech |
| **UIKit Haptics** | Tactile feedback for correct/wrong answers |
| **@AppStorage** | Persistent settings and progress (no backend) |
| **Accessibility APIs** | VoiceOver, Dynamic Type, high contrast |

---

## 📁 Project Structure

```
SaathiLearn.swiftpm/
├── Package.swift
└── Sources/
    ├── SaathiLearnApp.swift       # @main App entry
    ├── ContentView.swift           # Tab navigation
    ├── Models/
    │   └── WordModel.swift         # 30 words + ProgressStore
    ├── Helpers/
    │   ├── SpeechManager.swift     # AVSpeechSynthesizer wrapper
    │   └── HapticManager.swift     # UIKit haptics
    └── Views/
        ├── HomeView.swift          # Animated home + stats
        ├── LearnView.swift         # Card learning mode
        ├── PracticeView.swift      # Quiz + confetti
        └── SettingsView.swift      # Accessibility settings
```

---

## 🚀 How to Run

### Requirements
- Xcode 26+ **or** Swift Playgrounds 4.6+
- iOS 17+ device or simulator

### Steps
1. Clone this repo
2. Rename the `SaathiLearn` folder to `SaathiLearn.swiftpm`
3. Double-click to open in Swift Playgrounds or Xcode
4. Run on any iOS 17 simulator

```bash
git clone https://github.com/antima121-bit/SaathiLearn.git
cd SaathiLearn
# Rename to .swiftpm and open in Xcode
```

---

## 💡 Why SaathiLearn?

As a CS student researching Hindi-English Neural Machine Translation, I realized that AI can translate words — but it can't help a child who struggles to **read** them.

In rural India, 1 in 5 children has a learning difficulty. Most go undiagnosed. There are no specialist teachers, no reliable internet, and no tools that meet them where they are.

SaathiLearn puts the child first:
- **Visual first** — emoji before text
- **Audio first** — hear it before reading it
- **Hindi bridge** — familiar language as a stepping stone
- **Offline first** — works in a village with no signal

---

## 🏆 Swift Student Challenge 2026

This app was submitted to Apple's Swift Student Challenge 2026.

**Judging criteria addressed:**
- ✅ Technical accomplishment (SwiftUI, AVFoundation, Accessibility APIs)
- ✅ Creativity (emoji-visual learning, Hindi-English bridge, dyslexia font)
- ✅ Social Impact (children with learning disabilities in underserved communities)

---

## 👩‍💻 Author

**Antima Mishra**
B.Tech Computer Science & Engineering
Galgotias University, Greater Noida, India

📧 antimamishra113@gmail.com
🔬 Research: Neural Machine Translation (Hindi–English)

---

## 📄 License

MIT License — feel free to learn from and build upon this project.

> Built with ❤️ for Swift Student Challenge 2026 | SaathiLearn — साथी के साथ सीखो
