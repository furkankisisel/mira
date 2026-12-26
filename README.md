# 🌟 Mira — Habits, Mood, Dreams & Money, in One Calm Place

<div align="center">

  <img src="assets/icons/miralogo.png" alt="Mira Logo" width="120" style="border-radius: 28px; box-shadow: 0 10px 30px rgba(0,0,0,0.15);" />

  <h3>Small daily habits, a hand-drawn world that grows with you.</h3>

  <p>
    A personal habit, mood, dream and budget tracker for iOS and Android, built with <b>Flutter</b>. Offline-first, with optional private rooms to keep habits together with friends.
  </p>

  <p>
    <a href="#-key-features">Key Features</a> •
    <a href="#-architecture--tech-stack">Architecture</a> •
    <a href="#-engineering-highlights">Engineering Highlights</a> •
    <a href="#-getting-started">Getting Started</a> •
    <a href="#-testing--code-quality">Testing & Quality</a>
  </p>

  <p>
    <img src="https://img.shields.io/badge/Flutter-3.47-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
    <img src="https://img.shields.io/badge/Dart-3.5+-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
    <img src="https://img.shields.io/badge/License-MIT-blue?style=for-the-badge" alt="License" />
    <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS-orange?style=for-the-badge" alt="Platform" />
    <img src="https://img.shields.io/badge/i18n-14%20Languages-teal?style=for-the-badge" alt="i18n" />
  </p>

</div>

---

## 📱 Visual Showcase

<div align="center">
  <table>
    <tr>
      <td align="center" width="25%">
        <img src="store/iosen/tel1.jpeg" alt="Dream it, hang it, share it" width="200" /><br/>
        <b>Dream it, hang it, share it</b><br/>
        <sub>Sky, Garden and Album: vision boards you can share side by side with what you lived</sub>
      </td>
      <td align="center" width="25%">
        <img src="store/iosen/tel2.jpeg" alt="Climb to the top with friends" width="200" /><br/>
        <b>Climb to the top with friends</b><br/>
        <sub>Private rooms with a shared summit, ranking and wall</sub>
      </td>
      <td align="center" width="25%">
        <img src="store/iosen/tel3.jpeg" alt="Every habit is a stitch" width="200" /><br/>
        <b>Every habit is a stitch</b><br/>
        <sub>Habits knit a garment; skip a day and nothing unravels</sub>
      </td>
      <td align="center" width="25%">
        <img src="store/iosen/tel4.jpeg" alt="Can't decide? Crack an egg" width="200" /><br/>
        <b>Can't decide? Crack an egg</b><br/>
        <sub>A small nudge when you cannot pick the next habit</sub>
      </td>
    </tr>
    <tr>
      <td align="center" width="25%">
        <img src="store/iosen/tel5.jpeg" alt="Your whole week on one screen" width="200" /><br/>
        <b>Your whole week on one screen</b><br/>
        <sub>Weekly view of habits, tasks and plans</sub>
      </td>
      <td align="center" width="25%">
        <img src="store/iosen/tel6.jpeg" alt="Track your mood like the weather" width="200" /><br/>
        <b>Track your mood like the weather</b><br/>
        <sub>A monthly mood sky with yarn-ball days</sub>
      </td>
      <td align="center" width="25%">
        <img src="store/iosen/tel7.jpeg" alt="See where your money goes" width="200" /><br/>
        <b>See where your money goes</b><br/>
        <sub>Monthly and yearly finance overview with a daily budget</sub>
      </td>
      <td align="center" width="25%">
        <img src="store/iosen/tel8.jpeg" alt="Eight themes, eight landscapes" width="200" /><br/>
        <b>Eight themes, eight landscapes</b><br/>
        <sub>Hand-drawn landscapes, from Cotton to Nordic Fjord</sub>
      </td>
    </tr>
  </table>
</div>

---

## ✨ Key Features

- **🌤️ Habits that grow a world:** Yes/no, numeric and time-based habits with subtasks, weekday and interval schedules. Every habit is a stitch in a knitted garment; skipping a day never unravels it.
- **🪄 Live Rhythm:** A daily rhythm that learns from when you actually complete things.
- **🌌 Sky, Garden & Album:** Dream boards you can hang, restyle with ready-made layouts, and share side by side with what you really lived.
- **🧠 Mood like the weather:** A monthly mood sky with a yarn-ball for every day.
- **💸 Finance:** Monthly and yearly overview, a daily budget and installments, all stored on the device.
- **🥚 Decision eggs, coin flip & wheel:** Small helpers for when you cannot pick the next thing.
- **🗓️ Weekly view & quick create:** Your habits, tasks and plans on one screen.
- **👥 Private rooms:** Shared summits, rankings, a wall and nudges with friends. Rooms have rules, and members can report and block each other.
- **🧩 Home screen widgets:** Android and iOS widgets for habits, vision boards, mood and dreams, tappable straight into the app.
- **🎨 Eight hand-drawn themes** and a personality test that suggests starter habits, computed on the device.
- **☁️ Backup:** Optional backup to the user's own Google Drive.
- **🗑️ Account deletion:** Deleting the account removes the user's rooms data and profile server-side.
- **🌍 Localization:** 14 languages including Turkish, English, German, French, Japanese, Arabic and Spanish.

---

## 🏗️ Architecture & Tech Stack

Mira is structured as **feature-first** modules, each with its own models, repositories and screens.

```
lib/
├── config/              # App configuration and constants
├── core/                # Shared helpers
├── design_system/       # UI components, tokens and the eight themes
├── features/            # Feature modules
│   ├── habit/  knitting/  rhythm/  schedule/  timer/  quick_create/
│   ├── dreams/  vision/  memories/  future/
│   ├── mood/  finance/  games/  gamification/
│   ├── social/          # Rooms, ranking, wall, report and block
│   ├── auth/  onboarding/  profile/  backup/  notifications/
├── l10n/                # 14 ARB localization bundles
├── models/  providers/  services/  ui/
└── main.dart
ios/MiraWidgets/         # iOS home screen widgets (WidgetKit)
functions/               # Firebase Cloud Functions (account deletion, cleanup)
```

### 🧰 Technology Matrix

| Layer | Technologies / Packages |
|---|---|
| **Framework** | [Flutter](https://flutter.dev/) (Dart ^3.5.0) |
| **State Management** | [Provider](https://pub.dev/packages/provider) |
| **Local Storage** | `shared_preferences`, `flutter_secure_storage` |
| **Cloud & Backend** | `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_messaging`, Cloud Functions |
| **Sign-in** | Sign in with Apple, Google Sign-In |
| **Ads** | `google_mobile_ads` (one banner in the rooms area) |
| **Background & OS** | `flutter_local_notifications`, `home_widget`, `wakelock_plus` |
| **Graphics & Motion** | `lottie`, `fl_chart`, `flutter_staggered_animations` |
| **Quality & Tests** | `flutter_test`, `mocktail`, `flutter_lints` |

---

## ⚡ Engineering Highlights

### 1. 🧶 Forgiving streaks
Habits and focus time knit a garment one day at a time. A missed day never unravels it, and the first habit of the day counts most, so nobody gets ahead by ticking off a long list.

### 2. 🧩 Widgets that write back
Ticks made on the home screen widgets are collected through a native channel and applied to the habit data when the app opens, on both Android and iOS.

### 3. 🛡️ Moderation built in
Room notes, nudges and room names are filtered, rules must be accepted before posting, and any member can report or block another. Account deletion removes the user's posts, nudges, progress and membership, and hands a room over to another member when its owner leaves.

### 4. 🔒 Zero-leak security
Third-party keys and production identifiers are kept out of version control and injected at build time.

### 5. 📱 iOS UIScene lifecycle
The iOS runner uses the UIScene lifecycle required by the iOS 27 SDK.

---

## 🧪 Testing & Code Quality

Code quality is enforced via automated CI/CD pipelines on every Pull Request and branch push:

- **Static Analysis:** `flutter analyze` runs on every push and pull request.
- **Automated Tests:** unit and widget tests (streaks, rhythm, moderation, repositories, widgets) run with `flutter test`.

To run verification locally:

```bash
# Run static analysis
flutter analyze

# Run all test suites
flutter test
```

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (`>= 3.5.0`)
- [Dart SDK](https://dart.dev/get-dart) (`>= 3.5.0`)
- Android Studio / Xcode for emulator or physical device execution

### 1. Clone the Repository
```bash
git clone https://github.com/furkankisisel/mira.git
cd mira
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Run
```bash
flutter run
```

*(Note: Firebase and Google Services configurations can be initialized using the standard `flutterfire configure` command).*

---

## 👥 Contributing & PR Process

Contributions, issues, and feature suggestions are welcome!
1. Fork the project
2. Create your Feature Branch (`git checkout -b feature/AmazingFeature`)
3. Commit your Changes (`git commit -m 'feat: Add some AmazingFeature'`)
4. Push to the Branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request (using our PR template)

---

## 📄 License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.

<div align="center">
  <sub>Crafted with passion by <b>Furkan Çalık</b> • Designed for human wellness & potential.</sub>
</div>
