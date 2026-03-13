# GoSave

Simple offline budgeting/saving mobile app for two users (you and your wife).
Stores different types of savings modules per account using Hive, so it works
without data or Wi‑Fi.

## Features

- Two predefined accounts (Me & Wife)
- Add / edit / delete savings modules (e.g. "Emergency", "Vacation", etc.)
- Amount tracking with total shown in app bar
- Persistent local storage with Hive
- Minimal, realistic UI ready to extend

## Getting started

1. **Install Flutter** and verify with `flutter doctor`.
2. Add Android SDK or run on Linux desktop.
3. From project root:
   ```bash
   flutter pub get
   flutter packages pub run build_runner build --delete-conflicting-outputs
   ```
4. Run on a device or emulator:
   ```bash
   flutter run -d <device-id>
   ```
5. To build for release, use `flutter build apk` (after installing Android SDK) or
   other targets.

## Extending the app

- Change account names in `lib/screens/account_selection_screen.dart`.
- Add more fields to `SavingModule` and regenerate adapters.
- Swap Hive for `sqflite` if you prefer a relational database.

Enjoy your offline budget tracker! 🎯

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
