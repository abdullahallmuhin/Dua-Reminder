# Dua Reminder — Prayer Times, Bangladesh Locations & Languages

## Confirmed product requirements

### Prayer times
- Default prayer-time source must follow the published prayer timetable of Bangladesh Jamiyat Ahl-al-Hadith (বাংলাদেশ জমঈয়তে আহলে হাদীস).
- Do not label a generic calculation preset as the organization's official method unless its calculation parameters and local adjustments have been verified against an official publication.
- Prefer an official published timetable when one is available for the selected locality/date.
- Where no official locality-specific timetable is available, calculate from the selected locality's coordinates only after documenting and validating the method against the organization's published guidance/timetable. Clearly label calculated times as estimates.
- Show Fajr, sunrise, Dhuhr, Asr, Maghrib and Isha, next-prayer countdown, daily/monthly schedule, and per-prayer notification controls.
- Explain that local mosque jama'ah/iqamah times can differ from the beginning-of-prayer times.

### Full adhan audio and selectable recordings
- Include the adhan audio recordings supplied by the user in this project, including the separately identified Fajr adhan recording.
- Provide an in-app Adhan Audio Library where users can listen to a preview of each available recording before choosing it.
- Let the user choose a preferred recording as the default for all prayer notifications.
- Also allow an optional per-prayer override, so Fajr, Dhuhr, Asr, Maghrib and Isha can each use a different selected recording.
- Display clear recording names and playback duration; provide play/pause/stop controls and a way to restore the default selection.
- At each enabled prayer notification, play the complete selected adhan recording—not a short notification sound. Use Android-compatible background audio/foreground-service and notification handling, with required permissions and battery/background limitations explained to the user.
- Keep adhan audio alerts independently configurable for each prayer; do not silently enable them without user consent.
- Verify every supplied audio file can be decoded and played to completion. Preserve the special Fajr wording in the Fajr recording; do not trim or substitute it with an ordinary adhan recording.
- Do not claim the recordings are bundled in a release until the actual audio files have been added to app assets and the release build has been tested.

### Bangladesh administrative location selector
Provide cascading selectors for:
1. Division (বিভাগ)
2. District (জেলা)
3. Upazila/Thana (উপজেলা/থানা)
4. Union Parishad (ইউনিয়ন পরিষদ)
5. Where available, municipality/city corporation/ward and village/locality as additional levels.

Requirements:
- Use a maintained, verifiable Bangladesh administrative-boundary dataset; do not hand-type a partial list or claim completeness without validation.
- Selecting a parent level filters the child list.
- Save the selected locality and its coordinates; allow changing it later.
- Offer optional device-location detection, with explicit permission, as a shortcut—not as a replacement for manual selection.
- If a selected union/village has no verified coordinates, transparently fall back to the nearest verified administrative-centre coordinates and label the precision.

### App languages
Support three complete interface languages:
- বাংলা (Bangla)
- English
- العربية (Arabic)

Requirements:
- Language selector in Settings; remember the user's choice.
- Translate navigation, buttons, settings, reminders, errors, accessibility labels, dates, and prayer-time labels—not just the home screen.
- Arabic interface must support right-to-left layout; Bangla and English use left-to-right layout.
- Dua content remains available in original Arabic, with Bangla and English meanings/pronunciation where verified. Do not machine-translate religious text and present it as an authenticated translation without review.
- Provide a graceful fallback for missing translations and track translation coverage.

## Validation before release
- Verify the organization-specific timetable against its latest official publication and confirm the applicable calculation parameters/local corrections.
- Test representative locations across all 8 divisions and validate administrative hierarchy counts against an authoritative current dataset.
- Test language switching on every screen, including RTL layout and notification text.
- Test notification permission, scheduling, and per-prayer toggles on supported Android versions.
- Test each bundled adhan recording from preview through complete background playback, including screen locked and app backgrounded, on supported Android versions.
