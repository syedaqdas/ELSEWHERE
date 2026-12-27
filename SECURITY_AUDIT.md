# ELSEWHERE — Security Audit (Standalone Production Release)

- **Audit Date:** 2026-12-27
- **Package ID:** `com.elsewhere.app` · **Version:** `1.0.0+1`

## 1. Dependencies & Isolation
- Zero cloud backend, authentication, analytics, advertising, or paid SDKs are included in `pubspec.yaml` or `pubspec.lock`.
- Automated tests confirm zero cloud SDK imports and zero `print()` statements in `lib/`.
- Compiled APK inspection of `classes.dex` and `lib/arm64-v8a/libapp.so` returned **`0` matches** for cloud SDK classes or unrelated project identifiers; `0` suspicious ZIP entries.

## 2. Android Permissions & Manifest Hardening
Verified from compiled `AndroidManifest.xml` via `aapt2`:
- `android.permission.INTERNET` — Retained strictly for optional user-supplied HTTPS meme image URLs and user-tapped external HTTPS links.
- `com.elsewhere.app.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` — Standard AndroidX internal permission.
- Absent: `ACCESS_NETWORK_STATE`, `READ_GSERVICES`, storage, camera, microphone, contacts, SMS, phone, location, and `http://` query intents.
- `minSdkVersion="24"` · `targetSdkVersion="36"`
- `allowBackup="false"` · `fullBackupContent="false"` · `usesCleartextTraffic="false"`
- `debuggable` attribute absent.

## 3. Data Storage & Privacy Controls
- No email addresses, passwords, tokens, or account credentials are collected or transmitted.
- Local alias, private birth date (18+ validation only), interests, preferences, and curated feed cards live exclusively inside Android app-private storage (`SharedPreferences`) with backups disabled.
- **Erase local data** in Settings wipes all locally saved keys immediately.
- Strict input validation enforces username format/length/reserved names, 18+ age bounds, text length limits, and `https://`-only URLs (blocking `http://` and non-image extensions).

## 4. Code Optimization & Release Signing
- R8 minification (`isMinifyEnabled = true`) and resource shrinking (`isShrinkResources = true`) enabled with `android/app/proguard-rules.pro` stripping `Log.v`/`d`/`i` calls.
- Single `classes.dex` (`1,531,400` bytes). Font assets tree-shaken (`MaterialIcons` reduced 99.5%).
- Signed with a private `4096-bit RSA` (`SHA384withRSA`) PKCS12 certificate verified under APK Signature Scheme v2.
- `android/app/build.gradle.kts` fails closed if `android/key.properties` is absent — no debug-certificate fallback is allowed.
- `.gitignore` excludes all keystores (`*.jks`, `*.keystore`, `*.p12`), `android/key.properties`, `.env*`, credential files, build caches, and local IDE artifacts.

## 5. Residual Risks & Disclosures
1. **External HTTPS Media Hosts:** Loading an optional external meme image URL exposes the viewer's IP address to that third-party host.
2. **Unencrypted App-Private Storage:** Suitable for anonymous local preferences/notes inside Android's sandbox with backups disabled; future online auth tokens should use Android Keystore-backed encryption.
3. **Device Clock Countdown:** Countdown uses the device clock in standalone mode (disclosed in the UI).
4. **Self-Declared Age:** Adult 18+ eligibility is self-attested locally.
5. **Keystore Backup:** The private release keystore and `key.properties` are never uploaded to GitHub and must be backed up securely offline by the owner.
