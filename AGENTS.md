# OyunRadar — agent notes

## Toolchain pin (important)

- **Flutter is pinned to 3.41.9** (`C:\src\flutter`, detached HEAD on tag `3.41.9`).
  Do NOT run `flutter upgrade` blindly: Flutter >= 3.44 requires AGP 9, which
  breaks the current plugin stack (google_mobile_ads 6.x, flutter_local_notifications
  19.x, etc.). Upgrading means migrating those plugins first.
- Android toolchain: AGP 8.11.1, Gradle 8.14, Kotlin 2.2.20, NDK 28.2.13676358,
  Java 17, compileSdk/targetSdk 36.
- The Android SDK path contains a space (`Fatih Demir`), which breaks NDK strip
  during `bundleRelease`. A junction exists at `C:\AndroidSdk` -> the real SDK,
  and `flutter config --android-sdk` points there. If AAB builds fail with
  "failed to strip debug symbols", check that junction still exists.

## Verify

- `flutter analyze` — must stay clean
- `flutter test` — 170+ tests
- `flutter gen-l10n` after editing `lib/l10n/*.arb` (also runs on `pub get`;
  `flutter: generate: true` is set in pubspec)

## Release

- `tool/release.ps1 -Mode apk|aab` builds with production dart-defines
  (RAWG proxy, AdMob ids, support/privacy/terms URLs). Token is read from
  `..\proxy\.dev.vars`; keystore from `android/keystore.properties`.
- Release builds hard-fail without production AdMob id + keystore
  (`AppConfig.releaseIssues` + gradle `doFirst` check).
- Play requires 16 KB page-size alignment; verified on the release APK
  (all ELF LOAD segments p_align >= 16384).
