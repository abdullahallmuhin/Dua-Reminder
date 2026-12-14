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


## Admin-managed dua audio (Supabase)

The app supports a separate MP3 recitation for each dua/adhkar ID. Ordinary users can listen and save a downloaded copy for offline playback. Upload, replacement and deletion are restricted by Supabase Row Level Security to an authenticated account whose **app_metadata.role** is exactly `admin`.

### One-time backend setup
1. Create a Supabase project.
2. Run `supabase/audio_setup.sql` in the Supabase SQL Editor.
3. Create the owner's Auth user in Supabase Authentication.
4. In that user's **app_metadata**, set `{"role":"admin"}` from the Supabase dashboard. Do not set this in user-editable metadata.
5. Build the app with the project's URL and public anon key:
   `flutter build apk --release --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLIC_ANON_KEY`

The service-role key must never be placed in the app. Without the Supabase project credentials, the Admin Audio Panel displays setup instructions and cloud uploads are not active. MP3 files are limited to 20 MB by the included bucket setup.
