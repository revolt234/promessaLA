# AGENTS.md — promessaLA

Single-page **Flutter Web** digital invitation for Lorenzo e Angela's *Promessa di Matrimonio*.
Package name: `promessa` | Dart SDK: `^3.13.7` | UI language: Italian.

## Commands
- `flutter pub get` — install dependencies
- `flutter analyze` — lint (`package:flutter_lints/flutter.yaml`; excludes `build/**`, `web/**`)
- `flutter run -d chrome` — run locally on web
- `flutter build web` — production web build (pass `--base-href` if hosted under a subpath)

## Project Map
- `lib/main.dart` (1084 lines) — entire application (`InvitoApp`, `InvitoHomePage`, `_InvitoHomePageState`).
- `assets/busta.mp4` — intro envelope video played before fading into the invitation.
- `assets/ulivo.gif` — animated olive tree GIF (`1280×720`, 30 frames, visible tree `X=332..944`, `Y=20..700`, black background keyed out via `ColorFilter.matrix`) used as the content section background.
- `web/promessa-lorenzo-angela.ics` — downloadable iCalendar file for Apple/iOS (kept in CRLF via `.gitattributes` per RFC 5545).
- `web/index.html`, `web/manifest.json` — web shell & PWA manifest (currently default `promessa` / `#0175C2` placeholders).
- `.github/workflows/deploy.yml` — GitHub Pages deploy running `flutter build web --release --base-href "/promessaLA/"` and uploading `build/web`.
- `pubspec.yaml` — deps: `google_fonts`, `video_player`, `url_launcher`, `cupertino_icons`, `web` (used for `web.document.baseURI`).
- No `test/`, `android/`, or `ios/` directories exist yet.

## Architecture (`lib/main.dart`)
- **`InvitoApp`**: Material 3 theme (`GoogleFonts.montserratTextTheme()`), palette constants:
  - `verdeBosco` `#213A2D` | `verdeSalvia` `#4A6B57` | `verdeChiaro` `#EEF3EF` | `oroChampagne` `#C9A96E`
  - Display fonts: `alexBrush` (couple names), `cormorantGaramond` (headings, date, countdown digits).
- **`_InvitoHomePageState`**:
  - **Intro overlay** (`_buildVideoIntro`): fullscreen `VideoPlayer` for `assets/busta.mp4`, `"APRI L'INVITO"` button (`_apriInvito`), `"Salta"` button once playing, 900 ms `AnimatedOpacity` fade-out on completion (`_onVideoProgress`).
  - **Invitation content** (`_buildInvitationContent`): full-page `Stack` with a continuous background (`LayoutBuilder` anchoring `ulivo.gif` above the footer with `OverflowBox` + `BoxFit.fitHeight` so the 16:9 tree never letterboxes on mobile, plus `_CieloUlivoPainter` behind the whole top area so the header's curved corners match seamlessly) under a `Column` containing the curved gradient header (`_HeaderCurvaClipper` + `_HeaderAtmosferaPainter`, reusing `_ambientController`), a max-width 600 px column with 1 s `Timer.periodic` countdown (`_updateCountdown`, translucent boxes at 78% white) and translucent `_buildCard` sections (76% white), and the opaque footer:
    1. Location (`Tenuta Porta Ventura, Roccadaspide (SA)`) + Google Maps link.
    2. Time (placeholder `Ore --:--`).
    3. Save the date: Google Calendar URL + `.ics` download.
    4. RSVP: two contacts via `_buildRsvpContact` (WhatsApp + `tel:`).
    5. Footer.
  - External links use `_apriLink` (`LaunchMode.externalApplication`).

## Event Data (Keep in Sync)
When changing date, time, venue, or phone, update **all** occurrences:
- Couple: `Lorenzo e Angela`
- Date: `2027-06-02` (`_eventDate`, UI labels, Google Calendar `dates=20270602/20270603`, `web/promessa-lorenzo-angela.ics`)
- Time: TBD (`Ore --:--`, "Orario di inizio in fase di definizione", all-day calendar entries)
- Venue: `Tenuta Porta Ventura, Roccadaspide (SA)`
- Phones: Lorenzo `389 482 2431` (`+393894822431`), Angela `338 852 9671` (`+393894822431` / `+393388529671` in WhatsApp/`tel:` URLs and `.ics` description)

## Conventions & Gotchas
- Keep UI copy, code comments, and custom method names consistent with the existing Italian style.
- **Subpath deploy**: the `.ics` button (`_apriCalendarioApple`) resolves `promessa-lorenzo-angela.ics` via `web.document.baseURI` so it honors `<base href="/promessaLA/">` on GitHub Pages and opens with `webOnlyWindowName: '_self'` for iOS Safari/Calendar.
- **No unnecessary bloat**: prefer minimal, targeted edits in `lib/main.dart`; do not add packages or split files unless asked.
- Verify changes with `flutter analyze` and avoid leaving unused imports/vars.
