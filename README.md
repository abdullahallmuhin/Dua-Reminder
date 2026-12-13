# Dua Reminder - দোয়া রিমাইন্ডার

A Bengali-first Islamic daily-practice companion for Android and iOS, built with Flutter.

## Current foundation
- Bengali-first Material 3 interface with emerald, white and gold styling.
- Home dashboard and Quranic daily dua.
- Searchable starter dua library with Arabic, pronunciation, Bengali meaning and references.
- Favorite toggle for duas (currently in-memory).
- Digital tasbih with selectable goals and reset.
- Settings screen placeholders for reminders, language, dark mode and prayer-time location.

## Run locally
1. Install the Flutter SDK.
2. Run `flutter pub get`.
3. Run `flutter run`.

## Build Android APK
`flutter build apk --release`

## Development roadmap
1. Establish the cross-platform Flutter foundation and automated Android build.
2. Add a reviewed, source-verified dua and adhkar content library.
3. Persist favorites, tasbih counts and settings offline.
4. Add scheduled local notifications and reminder controls.
5. Add location-based prayer times with a transparent calculation method and manual city selection.
6. Add Qibla, Hijri calendar, audio recitation and expanded Quran/Hadith references.
7. Add accessibility, language options, dark mode, tests and release checks.

## Religious content policy
Quran references are shown with each Quranic dua. Hadith-based content will only be included with its source and grading where verifiable. No prayer time or religious authenticity claim should be fabricated.

## Status
This is the initial app foundation, not the completed feature set. Android APK builds are automated through GitHub Actions after each push. iOS release builds require Apple's signing and distribution setup.
