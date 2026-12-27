# ELSEWHERE — Build & APK Verification Log

- **Date:** 2026-12-27
- **APK Asset:** `ELSEWHERE-v1.0.0-production.apk` (attached to GitHub Release `v1.0.0`)
- **File Size:** `54,215,488` bytes (`51.7 MB`)
- **APK SHA-256:** `F0FE4391E4DD4FF2C1B7414A2E1341DF9DE7ECA06EEF5A25BA51A5A07B86559E`

## Build Toolchain
- Flutter `3.41.4` (stable) / Dart `3.11.1`
- JDK: OpenJDK `21.0.9`
- Android SDK: `android-36.1`, build-tools `36.1.0`, NDK `28.2.13676358`
- Android Gradle Plugin: `8.11.1` · Kotlin Gradle Plugin: `2.2.20`
- Command: `flutter build apk --release` (exit code `0`, `95.5s`)
- Optimization: R8 `isMinifyEnabled = true`, `isShrinkResources = true`

## `aapt2 dump badging` (Key Fields)
```text
package: name='com.elsewhere.app' versionCode='1' versionName='1.0.0' platformBuildVersionName='16' platformBuildVersionCode='36' compileSdkVersion='36' compileSdkVersionCodename='16'
targetSdkVersion:'36'
uses-permission: name='android.permission.INTERNET'
uses-permission: name='com.elsewhere.app.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION'
application-label:'ELSEWHERE'
application-icon-160:'res/BW.xml'
application: label='ELSEWHERE' icon='res/BW.xml'
launchable-activity: name='com.elsewhere.app.MainActivity'  label='' icon=''
native-code: 'arm64-v8a' 'armeabi-v7a' 'x86_64'
```

## `aapt2 dump xmltree` Security Flags
```text
minSdkVersion=24
allowBackup=false
fullBackupContent=false
usesCleartextTraffic=false
(debuggable attribute absent)
```

## `apksigner verify --verbose --print-certs`
```text
Verifies
Verified using v1 scheme (JAR signing): false
Verified using v2 scheme (APK Signature Scheme v2): true
Verified using v3 scheme (APK Signature Scheme v3): false
Number of signers: 1
Signer #1 certificate DN: CN=ELSEWHERE App, OU=Mobile, O=ELSEWHERE, L=Bengaluru, ST=KA, C=IN
Signer #1 certificate SHA-256 digest: d3183135361d71fe83c84b4e04f7954579743eec09290bfedf6b47ea9ee58f7e
Signer #1 certificate SHA-1 digest: 92f59f1520f3ae990d09241476b2344db092d750
Signer #1 certificate MD5 digest: 8bb5c5e75f348c6eccd02bdb6f703627
Signer #1 key algorithm: RSA
Signer #1 key size (bits): 4096
Signer #1 public key SHA-256 digest: 6e95259d9bdecaeea7d6bfe08580b7d59e47f35d1697baaaffb824553e852d91
```

## `zipalign -c -v 4`
```text
Verification successful
```

## Binary Cleanliness Check
- `SUSPICIOUS_ENTRIES=0`
- `BINARY_MATCHES=0` (`classes.dex` + `lib/arm64-v8a/libapp.so`)
- `DEX_COUNT=1` (`classes.dex`, `1,531,400` bytes)
- `NATIVE_LIBS_UNCOMPRESSED=52,629,368` bytes (`arm64-v8a`, `armeabi-v7a`, `x86_64`)

## Automated Tests & Static Analysis
- `flutter pub get`: Passed
- `dart format lib test`: Passed (`84` files)
- `flutter analyze`: Passed (`No issues found!`)
- `flutter test`: Passed (`42 / 42` tests)

## Not Executed in Build Environment
- On-device / emulator runtime smoke test (no Android device or emulator connected).
- Play Store `.aab` bundle build.
