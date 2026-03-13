# 🕷️ SpiderQuiz

> A feature-rich flashcard quiz app built with Flutter — study smarter, track progress, ace every test.

![SpiderQuiz Banner](screenshots/banner.png)
## 📱 Screenshots

| Splash Screen                 | Calculator                             |
|-------------------------------|----------------------------------------|
| ![Home](screenshots/home.png) | ![create deck](screenshots/create.png) |

---

## 📱 Screenshots

<table>
  <tr>
    <td align="center">
      <img src="screenshots/home.png" width="200"/><br/>
      <b>Home Screen</b>
    </td>
    <td align="center">
      <img src="screenshots/deck.png" width="200"/><br/>
      <b>Deck View</b>
    </td>
    <td align="center">
      <img src="screenshots/quiz.png" width="200"/><br/>
      <b>Quiz Mode</b>
    </td>
    <td align="center">
      <img src="screenshots/results.png" width="200"/><br/>
      <b>Results</b>
    </td>
  </tr>
  <tr>
    <td align="center">
      <img src="screenshots/create.png" width="200"/><br/>
      <b>Create Deck</b>
    </td>
    <td align="center">
      <img src="screenshots/stats.png" width="200"/><br/>
      <b>Stats Dashboard</b>
    </td>
    <td align="center">
      <img src="screenshots/flip.png" width="200"/><br/>
      <b>Card Flip</b>
    </td>
    <td align="center">
      <img src="screenshots/edit.png" width="200"/><br/>
      <b>Edit Card</b>
    </td>
  </tr>
</table>

> 📸 To add screenshots: create a `screenshots/` folder in the project root and add your PNG images.

---

## ✨ Features

- 📚 **Create & Edit Decks** — Organize flashcards by subject with custom emojis
- 🃏 **Flip Card Quiz Mode** — Tap to reveal answers with a smooth 3D flip animation
- 📊 **Score Tracking** — Track accuracy per card and per deck, with personal high scores
- 🗂️ **Multiple Subjects** — Math, Science, History, Geography, Programming & more
- 🚫 **Duplicate Detection** — Highlights duplicate deck names in red before you create
- 💾 **Persistent Storage** — Your decks & scores are saved locally via SharedPreferences
- 🎨 **Spider Theme** — Dark red aesthetic with deep black cards

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK ≥ 3.0.0 → [Install Flutter](https://docs.flutter.dev/get-started/install)
- Dart SDK ≥ 3.0.0 (included with Flutter)
- Android Studio (for NDK/SDK tools) or VS Code with Flutter extension

### Setup

```bash
# 1. Clone the repository
git clone https://github.com/spidertabs/spiderquiz.git
cd spiderquiz

# 2. Install dependencies
flutter pub get

# 3. Run the app
flutter run                    # Choose a device when prompted
flutter run -d chrome          # Run in browser
flutter run -d emulator-5554   # Run on Android emulator
```

### Build APK for Android

```bash
# Full APK (all devices)
flutter build apk --release

# Split by CPU architecture (smaller file size)
flutter build apk --split-per-abi --release
# → build/app/outputs/flutter-apk/app-arm64-v8a-release.apk  (modern phones)
# → build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk (older phones)

# Install directly to connected device
adb install build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

---

## 📁 Project Structure

```
spiderquiz/
├── lib/
│   ├── main.dart                   # App entry point
│   ├── theme.dart                  # Colors, fonts, global theme
│   ├── models/
│   │   └── flashcard.dart          # Flashcard & Deck data models
│   ├── providers/
│   │   └── deck_provider.dart      # State management (Provider pattern)
│   └── screens/
│       ├── home_screen.dart        # Main screen — deck list by subject
│       ├── deck_screen.dart        # Deck detail — view/add/delete cards
│       ├── quiz_screen.dart        # Quiz mode with flip animation & scoring
│       ├── create_deck_screen.dart # Create a new deck
│       ├── edit_card_screen.dart   # Edit an existing card
│       └── stats_screen.dart       # Overall stats dashboard
├── assets/
│   ├── icon.png                    # App launcher icon
│   └── spiderquiz_icon.svg         # Source icon SVG
├── screenshots/                    # App screenshots (add your own)
├── android/                        # Android-specific config
├── ios/                            # iOS-specific config
├── web/                            # Web-specific config
└── pubspec.yaml                    # Dependencies
```

---

## 🧠 Flutter Concepts Used

| Concept | Where Used |
|---|---|
| `StatelessWidget` | HomeScreen, StatsScreen, card widgets |
| `StatefulWidget` | QuizScreen (flip animation), CreateDeckScreen |
| `Provider` | DeckProvider — global state management |
| `AnimationController` | Flip card 3D animation in QuizScreen |
| `SharedPreferences` | Saving decks & scores between sessions |
| `SliverAppBar` | Collapsible header on HomeScreen |
| `ChangeNotifier` | DeckProvider notifies UI of changes |
| `Consumer<T>` | Rebuilds only widgets that need the data |
| `TextEditingController` | Persistent text input across rebuilds |

---

## 📦 Dependencies

```yaml
provider: ^6.1.1           # State management
shared_preferences: ^2.2.2  # Local storage
uuid: ^4.2.1               # Unique IDs for decks/cards
google_fonts: ^6.1.0       # Space Grotesk font
fl_chart: ^0.66.0          # Charts (ready for v2)
lottie: ^3.0.0             # Animations (ready for v2)
```

---

## 🎯 Roadmap (v2 Ideas)

- [ ] Import/export decks as JSON or CSV
- [ ] Spaced repetition algorithm (show harder cards more often)
- [ ] Image cards (add a photo to the front)
- [ ] Cloud sync with Firebase
- [ ] Dark/Light theme toggle
- [ ] Card search & filter
- [ ] Study streak tracker
- [ ] Share decks with friends

---

## 📸 How to Add Screenshots

1. Run the app on your emulator or phone
2. Take screenshots of each screen
3. Create a `screenshots/` folder in the project root
4. Save them as `home.png`, `deck.png`, `quiz.png`, `results.png`, `create.png`, `stats.png`, `flip.png`, `edit.png`

On Android emulator, press **Ctrl+S** or use the camera button in the emulator sidebar to take a screenshot.

---

## 👨‍💻 Author

**spidertabs**

- GitHub: [@spidertabs](https://github.com/spidertabs)
- Email: spider.tabs@gmail.com

---

## 📄 License

This project is licensed under the MIT License — see [LICENSE](LICENSE) for details.

---

<p align="center">Made with ❤️ and Flutter 🕷️</p>