# Trade Vocabulary Cards

[![Flutter CI](https://github.com/yunusemrekayadev/trade-vocabulary-cards/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/yunusemrekayadev/trade-vocabulary-cards/actions/workflows/ci.yml)

Practice the English vocabulary you need on the job. This offline Flutter app is project 02 in the Flutter portfolio.

## Screenshots

| Daily review | Deck library | Recall a term | Settings |
| --- | --- | --- | --- |
| <img src="docs/screenshots/daily-review.png" alt="Daily study dashboard with a teal gradient banner, due and reviewed counts, today's progress, and vocabulary decks" width="200"> | <img src="docs/screenshots/deck.png" alt="IT Support deck with a search field and an expanded term showing its example and next review date" width="200"> | <img src="docs/screenshots/recall.png" alt="A flash card showing an English term, its Turkish meaning, a workplace example, and four color-coded recall ratings" width="200"> | <img src="docs/screenshots/settings.png" alt="Settings with segmented appearance and language pickers" width="200"> |
| <img src="docs/screenshots/daily-review-dark.png" alt="Daily study dashboard in dark mode" width="200"> | <img src="docs/screenshots/deck-dark.png" alt="Deck library in dark mode" width="200"> | <img src="docs/screenshots/recall-dark.png" alt="Recall card in dark mode" width="200"> | <img src="docs/screenshots/settings-dark.png" alt="Settings in dark mode" width="200"> |

## Features

- Study 24 English terms in three decks covering IT Support, Hospitality, and Workshop.
- Review the daily queue across all decks, or focus on one deck.
- Recall the Turkish meaning before revealing the answer and a workplace example.
- Rate recall as Again, Hard, Good, or Easy. See how many terms remain due.
- Search a deck in either language and expand terms to see usage and the next review date.
- Follow today's progress on the home screen and see how much of each deck you have studied.
- Keep progress offline. Open **Settings** from the home screen to choose **Light**, **Dark**, or **System** appearance and switch between **English** and **Türkçe**. Your choices are saved on the device.

## Design

The interface uses a Material 3 theme built in `lib/core/study_theme.dart`, with matching light and dark modes.

| Element | Choice |
| --- | --- |
| Brand | A teal-to-cyan gradient (`#0F766E` to `#0891B2`) for the home banner and accents. |
| Deck accents | Blue for IT Support, pink for Hospitality, and amber for Workshop. |
| Recall ratings | Red for Again, amber for Hard, green for Good, and blue for Easy. |
| Components | Rounded cards, filled search fields, segmented settings pickers, and an animated answer reveal. |

Colors that `ColorScheme` does not cover live in the `StudyPalette` theme extension. Read them with `StudyPalette.of(context)`.

## Technical choices

| Technology | Reason |
| --- | --- |
| Flutter and Material 3 | A shared, responsive interface with standard controls, screen-reader labels, and scrollable layouts. |
| Riverpod | One asynchronous progress controller feeds the derived daily queue. Provider overrides inject the catalog, repository, and clock in tests. |
| go_router | Defines the daily review, deck library, review session, and settings routes. |
| Hive CE | Each card has a stable key and one small progress record. A local key-value box fits these reads and writes. |
| Flutter Secure Storage | Stores the randomly generated Hive encryption key through platform secure storage. |
| Flutter localization and ARB | Generates typed English and Turkish strings, including plural forms. |

## Architecture

```mermaid
flowchart TD
    UI["Material 3 screens and go_router"] --> PROVIDERS["Riverpod state and derived daily queue"]
    PROVIDERS --> SCHEDULER["Pure Dart spaced repetition"]
    PROVIDERS --> CONTRACT["StudyRepository and typed results"]
    HIVE["HiveStudyRepository"] -. implements .-> CONTRACT
    HIVE --> BOX[("Encrypted Hive CE values")]
    STARTUP["Startup and provider overrides"] --> HIVE
    STARTUP --> JSON["Bundled curriculum"]
    STARTUP --> KEY["Platform secure storage"]
    KEY --> BOX
```

```text
.
├── .github/workflows/ci.yml
├── android/
├── ios/
├── assets/decks.json
├── docs/screenshots/       # light and dark screenshots
├── integration_test/study_flow_test.dart
├── lib/
│   ├── core/                # startup and Material 3 theme
│   ├── features/study/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   ├── l10n/
│   ├── main.dart
│   └── study_app.dart
├── test/
├── tool/check_coverage.dart
├── pubspec.yaml
└── pubspec.lock
```

## Storage and review rules

The app loads the bundled versioned curriculum from `assets/decks.json`. Keep each card ID stable when correcting a term or example so existing progress remains linked to it. First launch initializes the `study_v1` Hive box in the application support directory. The app runs without accounts, API keys, or a database server.

| Hive key | Version 1 value |
| --- | --- |
| `card:<id>` | `dueDay`, `lastReviewDay`, `stage` from 0 to 7, and `attempts`. |
| `preferences` | Interface `language` and `theme`. |

Each value includes a `version` field. Hive encrypts the record values. Record keys use public curriculum IDs. A calendar day is encoded as the offset from 1970-01-01, using the local date components so a change in day length does not move a due date.

Good advances one stage through the interval ladder of 1, 3, 7, 14, 30, 60, 120, and 180 days. Easy advances up to two stages and uses the next longer interval. Hard keeps the current stage and halves its interval with a minimum of one day. Again resets the stage and leaves the card due today. Each due card appears once per session, so a missed card stays available for another session.

## Install and run

Use Flutter **3.47.7** and Dart **3.13.5**. For Android, install the Android SDK and use a device or emulator. For iOS, use macOS with Xcode and configure the Runner signing team for a physical device.

```bash
git clone https://github.com/yunusemrekayadev/trade-vocabulary-cards.git
cd trade-vocabulary-cards
flutter pub get --enforce-lockfile
flutter gen-l10n
flutter devices
flutter run
```

## Tests and CI

```bash
flutter analyze
flutter test --coverage
dart run tool/check_coverage.dart
flutter test integration_test -d emulator-5554
flutter build apk --debug
```

Use the device ID shown by `flutter devices`. Unit tests cover scheduling, catalog validation, and encrypted Hive persistence. Widget tests cover recall, retry, search, theme, and language. Android integration tests exercise native secure startup and complete a review before reopening the encrypted box.

GitHub Actions checks formatting, analysis, tests, the **60%** line coverage gate, and the Android build. Successful pushes or manual runs on `main`, `dev`, and `test` record the preview under the matching GitHub Environment. The workflow's **Artifacts** section contains the debug APK.

| Branch and environment | Role |
| --- | --- |
| `dev` | Integrate feature changes. |
| `test` | Check a candidate build. |
| `main` | Keep the verified portfolio baseline. |

Use Conventional Commits such as `feat: add a hospitality deck` or `fix: preserve the current review after a failed write`.

## Engineering skills demonstrated

A deterministic domain scheduler, asynchronous Riverpod state, dependency injection, an encrypted and versioned offline store, localized Flutter workflows, and tests that exercise persistence across a restart.

## Roadmap

- Reverse recall from Turkish to English.
- Optional pronunciation audio and additional trade-specific vocabulary.

## License

[MIT](LICENSE)
