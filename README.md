# ⚡ Kadak Utility

**Premium All-in-One Utility App** — Calculator · Timer · Alarm · Calendar

Built with Flutter 3.24+, Material 3, glassmorphic dark UI with neon accents (purple · cyan · pink · electric blue).

---

## Features

| Tab | What it does |
|-----|-------------|
| **⚡ Calculator** | Basic + Scientific mode (sin, cos, tan, log, ln, √, π, eˣ, x², xʸ…), live result preview, full history with persistence, copy on long-press |
| **⏱ Timer** | Animated gradient arc dial, quick presets (1–30 min), custom HH:MM:SS picker, +30s / −10s nudge, haptic + sound burst on finish |
| **⏰ Alarm** | Live analog clock face, multiple alarms, repeat days (once / daily / weekdays / weekends / custom), vibrate & snooze toggles, swipe-to-delete, local notifications |
| **📅 Calendar** | Full month grid (Mon–Sun), today highlight, selected-day sticky notes with persistence, swipe-to-delete notes |

---

## Tech Stack

- **Flutter 3.24+** · Dart 3.3+
- **State management** — `provider ^6.1`
- **UI** — `google_fonts` (Orbitron + Space Grotesk), `BackdropFilter` glassmorphism, Material 3
- **Notifications** — `flutter_local_notifications ^17`
- **Persistence** — `shared_preferences`
- **Date & Time** — `intl`

---

## Project Structure

```
lib/
├── main.dart                        # Entry point, providers bootstrap
├── app.dart                         # Animated splash + bottom-nav shell
├── core/
│   ├── constants/
│   │   ├── app_colors.dart          # Full neon colour palette
│   │   └── app_theme.dart           # Material 3 dark theme
│   └── widgets/
│       ├── glass_container.dart     # Reusable glassmorphic container
│       └── neon_button.dart         # Scale-animated neon button
└── features/
    ├── calculator/
    │   ├── calculator_provider.dart # Recursive-descent parser + history
    │   └── calculator_screen.dart   # Basic + Scientific button grid
    ├── timer/
    │   ├── timer_provider.dart      # Countdown state machine
    │   └── timer_screen.dart        # Gradient arc dial + controls
    ├── alarm/
    │   ├── alarm_model.dart         # Data class + JSON serialisation
    │   ├── alarm_provider.dart      # CRUD + local notifications
    │   └── alarm_screen.dart        # Analog clock + list + bottom-sheet editor
    └── calendar/
        ├── calendar_provider.dart   # Month nav + notes persistence
        └── calendar_screen.dart     # Grid calendar + notes section
```

---

## How to Run

### Prerequisites

```bash
flutter --version   # needs 3.24+
flutter doctor      # all checks green
```

### Clone & run

```bash
git clone <repo-url>
cd kadak-utility-app
flutter pub get
flutter run            # connected device or emulator
```

---

## Build APK (Android)

```bash
# Debug
flutter build apk --debug

# Release (unsigned)
flutter build apk --release

# Smaller split APKs per ABI
flutter build apk --split-per-abi --release
```

Output → `build/app/outputs/flutter-apk/app-release.apk`

---

## Build App Bundle for Play Store

```bash
flutter build appbundle --release
```

Output → `build/app/outputs/bundle/release/app-release.aab`

### Play Store Checklist

1. **Sign the bundle** — create a keystore, add `android/key.properties`, update `android/app/build.gradle` signingConfig  
2. **App ID** — `com.kadakutility.app` (change in `android/app/build.gradle` → `applicationId`)  
3. **Permissions already declared** in `AndroidManifest.xml`:  
   `POST_NOTIFICATIONS`, `SCHEDULE_EXACT_ALARM`, `VIBRATE`, `RECEIVE_BOOT_COMPLETED`  
4. **Target SDK** — follows Flutter default (SDK 34+)  
5. **Screenshots** — emulator 1080 × 1920 minimum  

---

## Build IPA (iOS)

```bash
flutter build ipa --release
```

Requires macOS + Xcode 15+ + active Apple Developer account.

---

## Customisation

| What to change | File |
|---------------|------|
| Accent colours | `lib/core/constants/app_colors.dart` |
| Fonts | `lib/core/constants/app_theme.dart` |
| Timer presets | `lib/features/timer/timer_screen.dart` → `_buildPresets()` |
| App name (Android) | `android/app/src/main/AndroidManifest.xml` → `android:label` |
| App name (iOS) | `ios/Runner/Info.plist` → `CFBundleDisplayName` |

---

## License

MIT — free to use, modify and publish.
