# ELSEWHERE

> **24 hours in someone else's world.**

ELSEWHERE is a minimalist, dark-editorial Android application built with Flutter and Material 3 around a simple concept: curating a quiet slice of your life — notes, music links, books, films, memes, and local gems — intended for anonymous, read-only, same-age daily feed exchanges anchored to 9:00 AM IST.

> **Release Status — Standalone Offline Edition (`v1.0.0+1`)**  
> This release operates **100% locally on-device**. All profile details, interests, preferences, and curated feed cards are stored privately on the phone via `SharedPreferences`. **Real-user matching, cross-device feed sharing, remote moderation, push notifications, and server-verified daily rotations are NOT active in this version** and require a future online backend. This app never simulates strangers or fabricates social activity.

---

## Features

- **Dark Editorial Design System**: Deep charcoal canvas (`#0E0E11`), obsidian black surfaces (`#050507`), muted violet (`#8E7CE8`) and lavender (`#BAB1F7`) accents, Space Grotesk / Inter typography, custom geometric branding, adaptive Android launcher icon, and dark native launch screen.
- **4-Step Local Onboarding**:
  1. Introduction to the 24-hour anonymous exchange concept.
  2. Transparent privacy-by-design breakdown for standalone offline storage.
  3. On-device anonymous alias setup and private date-of-birth check (18+ validation, stored locally only).
  4. Interest (`2–8`) and content preference selection.
- **Personal Feed Studio (Persistent Local Storage)**:
  - Create, edit, delete, and drag-to-reorder up to 24 curated cards.
  - Supports 7 card formats: **Note**, **Meme** (optional external `https://` image URL), **Music** link, **Book**, **Movie**, **Local Gem**, and **Interest**.
  - Edit feed title, intro, mood tag, and optional broad region vibe.
  - Live card preview while editing and full **Preview as stranger** mode.
  - Toggle feed status between **Ready** and **Draft** (persists across restarts).
- **Exchange Screen (Honest Standalone View)**:
  - Displays the live `9:00 AM IST` 24-hour cycle countdown clearly labeled as **Device clock**.
  - Clearly communicates that live stranger pairing requires a future online backend.
  - Shows local feed readiness summary and a 3-step overview of how online exchanges will work.
- **Privacy & Settings**:
  - Edit local alias, interests, preferences, feed header, and preview feed.
  - Local notification and future-matching opt-out preference toggles.
  - Dedicated Privacy & Local Storage and About screens.
  - One-tap **Erase local data** reset with explicit confirmation.
- **Safety & Security Defaults**:
  - Zero email, password, analytics, advertising, or cloud SDKs bundled.
  - Minimal Android permissions (`INTERNET` only for optional HTTPS images and user-tapped HTTPS links).
  - `allowBackup="false"`, `fullBackupContent="false"`, `usesCleartextTraffic="false"`.
  - R8 code minification, resource shrinking, and private 4096-bit RSA APK signing.

---

## Tech Stack

- **Framework:** Flutter `3.41.4` / Dart `3.11.1`
- **UI:** Material 3, custom dark theme, `google_fonts` (graceful system-font fallback offline)
- **State Management:** `flutter_riverpod`
- **Navigation:** `go_router`
- **Local Persistence:** `shared_preferences` (JSON serialization)
- **Utilities:** `intl`, `uuid`, `url_launcher` (`https://` external links only)
- **Build & Optimization:** Android Gradle Plugin `8.11.1`, Kotlin `2.2.20`, R8/ProGuard shrinking, `flutter_launcher_icons`

---

## Architecture

```text
lib/
  main.dart                 # App startup, portrait lock, SharedPreferences init
  app.dart                  # MaterialApp.router root & dark theme
  firebase_options.dart     # Inert standalone config flag (onlineBackendEnabled = false)
  theme/                    # Color tokens, spacing, typography, Material 3 ThemeData
  models/                   # Immutable domain models & JSON serialization
  utilities/                # RotationClock (IST 9 AM), AgeCalculator, Validators, PairUtils, UrlHelpers
  services/                 # AppBootstrap, LocalPreferencesService, ServerTimeService (device clock), Haptics
  repositories/             # LocalUserRepository, LocalFeedRepository, MatchingSelector, LocalSafetyRepository
  providers/                # Riverpod providers & state controllers
  routing/                  # GoRouter routes & local setup guards
  widgets/                  # Reusable cards, countdown pill, DOB picker, brand mark, banners
  screens/                  # Splash, Welcome, Onboarding, Main Shell, Exchange, Feed Studio, Settings
tool/
  generate_assets.dart      # Generates app icon, adaptive foreground, and native splash PNGs
test/
  models/                   # Model serialization & PII separation tests
  repositories/             # Matching invariant unit tests (retained domain logic)
  security/                 # Standalone isolation, manifest, Gradle, and .gitignore checks
  utilities/                # Rotation clock, age math, validator, and pair util tests
  widgets/                  # Restart persistence & widget rendering tests
```

---

## Getting Started

### Prerequisites
- Flutter SDK (`3.41.x` or compatible)
- Android SDK (API 36) & JDK 17/21

### Run Locally
```powershell
flutter pub get
flutter run
```

### Verify Code & Tests
```powershell
dart format lib test
flutter analyze
flutter test
```

### Build a Signed Release APK
Release builds fail closed unless a private release keystore is configured in `android/key.properties`:

1. Generate your own private keystore (never commit it):
   ```powershell
   keytool -genkeypair -keystore android/your-release.jks -storetype PKCS12 -alias your-alias -keyalg RSA -keysize 4096 -validity 10000
   ```
2. Create `android/key.properties` (gitignored):
   ```properties
   storeFile=your-release.jks
   storePassword=<your-store-password>
   keyAlias=your-alias
   keyPassword=<your-key-password>
   ```
3. Build:
   ```powershell
   flutter build apk --release
   ```

---

## Screenshots

_Device screenshots will be added in a future update after physical hardware testing._

---

## Testing Results (`v1.0.0+1`)

- `dart format lib test`: **Passed** (`84` files)
- `flutter analyze`: **Passed** (`No issues found!`)
- `flutter test`: **Passed** (`42 / 42` tests)
- `flutter build apk --release`: **Passed** (`51.7 MB`, R8-minified, resource-shrunk)
- `aapt2`, `zipalign`, `apksigner`: **Passed** (APK Signature Scheme v2 verified)

See [BUILD_VERIFICATION.md](BUILD_VERIFICATION.md) for full output and checksums.

---

## Limitations

- Standalone offline edition only — no live stranger pairing, cross-device sync, remote moderation, or push notifications.
- `google_fonts` loads Space Grotesk / Inter when online and falls back to system fonts offline.
- Countdown timer uses the device clock rather than an authoritative server clock.
- APK was verified via static analysis, automated tests, and Android packaging tools; physical device smoke testing is recommended before wide distribution.
- Google Play Store distribution requires generating an `.aab` bundle (`flutter build appbundle --release`) and completing Play Console listing/policy forms.

---

## Documentation

- [PRODUCTION_RELEASE_REPORT.md](PRODUCTION_RELEASE_REPORT.md)
- [SECURITY_AUDIT.md](SECURITY_AUDIT.md)
- [BUILD_VERIFICATION.md](BUILD_VERIFICATION.md)

## Download

Download the signed production APK from the **v1.0.0** GitHub Release rather than the source tree.
