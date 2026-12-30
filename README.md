# Puzzle Game

A premium, offline-first 2048 puzzle game built with Flutter for Android and iOS.

## Features
- Classic 4×4 2048 rules with four-direction swipe controls, score, and best-score tracking.
- Continue a saved game after restarting the app, with undo, restart, and new game.
- Adventure Mode with 30 unlockable levels and star ratings.
- Premium dark neon interface, statistics, settings, help, sound, music, and haptics.
- Local-only storage; no account or network connection is needed for gameplay.

## Development
Install Flutter (stable), then run:

```sh
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter run
```

## Android release
GitHub Actions builds an APK and AAB on pushes to `main` and publishes a GitHub Release after successful checks. Download the APK from the Actions artifact or Releases page. The release APK is named `puzzle.apk`.

## iOS
The same Flutter source includes the iOS target configuration. Build on a macOS runner with `flutter build ios --release --no-codesign`. App Store distribution requires Apple signing credentials and provisioning profiles, which must be configured as GitHub secrets; none are stored in this repository.

## Privacy
Game state is stored locally using SharedPreferences. No account, analytics, advertising SDK, or backend is configured.
