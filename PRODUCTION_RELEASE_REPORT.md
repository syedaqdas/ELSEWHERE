# ELSEWHERE — Production Release Report (Standalone Offline Edition)

- **Release Date:** 2026-12-27
- **Product:** ELSEWHERE — *"24 hours in someone else's world."*
- **Edition:** Standalone Local Edition (offline, on-device storage only)
- **Package ID:** `com.elsewhere.app`
- **Version:** `1.0.0+1` (`versionName='1.0.0'`, `versionCode='1'`)

## Artifact Summary
| File | Size | SHA-256 |
|---|---|---|
| `ELSEWHERE-v1.0.0-production.apk` | `54,215,488` bytes (`51.7 MB`) | `F0FE4391E4DD4FF2C1B7414A2E1341DF9DE7ECA06EEF5A25BA51A5A07B86559E` |

Distributed exclusively as a **GitHub Release (`v1.0.0`)** asset — not committed into the Git source tree.

## Signing Certificate (Private Production Key)
- **Keystore Type:** `PKCS12`, `RSA 4096-bit` (`SHA384withRSA`)
- **Storage:** Kept strictly local and excluded via `.gitignore` (never committed or uploaded).
- **Certificate DN:** `CN=ELSEWHERE App, OU=Mobile, O=ELSEWHERE, L=Bengaluru, ST=KA, C=IN`
- **Validity:** `2026-12-27` to `2054-05-14`
- **Certificate SHA-256 Fingerprint:** `d3183135361d71fe83c84b4e04f7954579743eec09290bfedf6b47ea9ee58f7e`
- **Certificate SHA-1 Fingerprint:** `92f59f1520f3ae990d09241476b2344db092d750`
- **APK Signature Scheme:** v2 verified (`apksigner verify --verbose --print-certs` → `Verifies`).
- **Debug Certificate Check:** Passed — not signed with `CN=Android Debug`.

## What Works Fully in `v1.0.0`
- **Welcome & 4-Step Local Onboarding:** Concept overview, privacy-by-design rules, local alias + private on-device DOB picker (18+ validation), and interests/preferences.
- **Persistent On-Device Storage:** Alias, age cohort, birth date, interests, preferences, feed metadata, cards, order, and `Ready`/`Draft` status persist across restarts via `SharedPreferences`.
- **Full Personal Feed Studio:** Create, edit, delete, drag-to-reorder, preview, and mark ready up to 24 curated cards across 7 formats (`Note`, `Meme` HTTPS URL, `Music`, `Book`, `Movie`, `Local Gem`, `Interest`).
- **Honest Exchange Screen:** Displays the live daily `9:00 AM IST` countdown (`Device clock`) and clearly communicates that real-user matching requires a future online backend. Zero fake strangers or simulated activity.
- **Settings & Data Reset:** Edit local alias, interests, preferences, feed header, Privacy & Local Storage info, About, and permanent **Erase local data** reset.

## Verification Results
| Step | Result |
|---|---|
| `flutter pub get` | **PASSED** — Zero cloud/backend SDK dependencies. |
| `dart format lib test` | **PASSED** — 84 files formatted. |
| `flutter analyze` | **PASSED** — `No issues found!` |
| `flutter test` | **PASSED** — **42 / 42 tests passed** |
| `flutter build apk --release` | **PASSED** — `95.5s`, exit code `0`, R8 & resource shrinking enabled (`51.7 MB`). |
| `aapt2`, `zipalign`, `apksigner` | **PASSED** — Package, version, label, minimal permissions, manifest flags, 4-byte alignment, and v2 private signature verified. |
| Binary Scan (`classes.dex` & `libapp.so`) | **PASSED** — `0` cloud SDK or private-project matches; `0` suspicious ZIP entries. |

## Known Limitations & Play Store Notes
1. **Offline Only:** Real-user matching, cross-device feed sharing, server-verified 9:00 AM IST rotations, remote moderation, and push notifications require a future online backend.
2. **Play Store Bundle Format:** Google Play requires an `.aab` bundle (`flutter build appbundle --release`) for new app submissions.
3. **Physical Device Testing:** Install and smoke-test the APK on Android hardware prior to wide distribution (no device/emulator was attached during the build).
4. **Offline Fonts:** `google_fonts` falls back to system fonts when offline; bundle `.ttf` files for identical offline typography.
5. **Play Console Requirements:** Store listing graphics, Privacy Policy URL, Content Rating, and Data Safety disclosures must be completed in Play Console.
