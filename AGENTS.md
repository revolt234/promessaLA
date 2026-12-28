# AGENTS.md — promessaLA

Single-page **Flutter Web** digital invitation for Lorenzo e Angela's *Promessa di Matrimonio*.
Package name: `promessa` | Dart SDK: `^3.13.7` | UI language: Italian.

## Commands
- `flutter pub get` — install dependencies
- `flutter analyze` — lint (`package:flutter_lints/flutter.yaml`; excludes `build/**`, `web/**`)
- `flutter run -d chrome` — run locally on web
- `flutter build web` — production web build (pass `--base-href` if hosted under a subpath)

## Project Map
- `lib/main.dart` (614 lines) — entire application (`InvitoApp`, `InvitoHomePage`, `_InvitoHomePageState`).
- `assets/busta.mp4` — intro envelope video played before fading into the invitation.
- `web/promessa-lorenzo-angela.ics` — downloadable iCalendar file for Apple/iOS.
- `web/index.html`, `web/manifest.json` — web shell & PWA manifest (currently default `promessa` / `#0175C2` placeholders).
- `pubspec.yaml` — deps: `google_fonts`, `video_player`, `url_launcher`, `cupertino_icons`, `web` (currently unused in `lib/main.dart`).
- No `test/`, `android/`, or `ios/` directories exist yet.

## Architecture (`lib/main.dart`)
- **`InvitoApp`**: Material 3 theme (`GoogleFonts.montserratTextTheme()`), palette constants:
  - `verdeBosco` `#213A2D` | `verdeSalvia` `#4A6B57` | `verdeChiaro` `#EEF3EF` | `oroChampagne` `#C9A96E`
  - Display fonts: `alexBrush` (couple names), `cormorantGaramond` (headings, date, countdown digits).
- **`_InvitoHomePageState`**:
  - **Intro overlay** (`_buildVideoIntro`): fullscreen `VideoPlayer` for `assets/busta.mp4`, `"APRI L'INVITO"` button (`_apriInvito`), `"Salta"` button once playing, 900 ms `AnimatedOpacity` fade-out on completion (`_onVideoProgress`).
  - **Invitation content** (`_buildInvitationContent`): max-width 600 px centered column with gradient header, 1 s `Timer.periodic` countdown (`_updateCountdown`), and `_buildCard` sections:
    1. Location (`Tenuta Porta Ventura, Roccadaspide (SA)`) + Google Maps link.
    2. Time (placeholder `Ore --:--`).
    3. Save the date: Google Calendar URL + `.ics` download.
    4. RSVP: WhatsApp (`wa.me/393894822431`) + `tel:+393894822431`.
    5. Footer.
  - External links use `_apriLink` (`LaunchMode.externalApplication`).

## Event Data (Keep in Sync)
When changing date, time, venue, or phone, update **all** occurrences:
- Couple: `Lorenzo e Angela`
- Date: `2027-06-02` (`_eventDate`, UI labels, Google Calendar `dates=20270602/20270603`, `web/promessa-lorenzo-angela.ics`)
- Time: TBD (`Ore --:--`, "Orario di inizio in fase di definizione", all-day calendar entries)
- Venue: `Tenuta Porta Ventura, Roccadaspide (SA)`
- Phone: `389 482 2431` (`+393894822431` in WhatsApp/`tel:` URLs and `.ics` description)

## Conventions & Gotchas
- Keep UI copy, code comments, and custom method names consistent with the existing Italian style.
- **Subpath deploy gotcha**: the `.ics` button uses `'${Uri.base.origin}/promessa-lorenzo-angela.ics'`, which ignores `<base href>` if served from a subpath.
- **No unnecessary bloat**: prefer minimal, targeted edits in `lib/main.dart`; do not add packages or split files unless asked.
- Verify changes with `flutter analyze` and avoid leaving unused imports/vars.
