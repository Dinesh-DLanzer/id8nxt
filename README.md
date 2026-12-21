# Fieldnote

Fieldnote is an offline-first shop visit log built with Flutter and Dart for Android and iOS, with a web target for local QA. Record a shop name, select one of four outcomes, and add an optional note. Today’s Visits shows the day’s entries, totals, and sync status. Retry a failed visit individually or use **Retry all** to process outstanding visits, including those from earlier days.

## Demo

- **Screen recording:** [Watch the walkthrough (`docs/demo.mp4`)](docs/demo.mp4) — captured in a `390×844` Chrome mobile viewport showing empty state, required-field validation, offline save (`Syncing` → `Failed`), **Retry** → `Synced`, and persistence across reload.

| Empty state | Offline save failed | Retried & synced |
| --- | --- | --- |
| ![Empty state](docs/empty.png) | ![Failed state](docs/failed.png) | ![Synced state](docs/synced.png) |

## Run and check

Use Flutter stable with a configured Android or iOS device, emulator, or simulator. Install the dependencies and launch the app from the project root.

```sh
flutter pub get
flutter run
```

For local web QA, run `flutter run -d chrome`. The project uses `flutter_test` for tests.

```sh
flutter test
flutter analyze
dart format .
```

## How to reproduce the demo flow

1. Open **Log a Visit**, enter a shop name and outcome, and tap **Save Visit**. Fieldnote saves the visit to local storage before automatically starting sync. The first attempt fails by design after about 1.5 seconds.
2. Tap **Retry** on the failed card. The same visit ID is reused, and the card changes to **Synced** without creating a second entry.
3. Close and relaunch the app on the same device that day. The visit and its synced status persist.

## Storage and sync

The Flutter UI uses a GetX controller, which reads and writes visits through a repository backed by Hive CE. `hive_ce_flutter` initializes local storage, UUID generates visit IDs, and `intl` formats dates and times.

The GetX controller starts attempts through the sync service, which calls a fake remote with the visit ID as its idempotency key. Visits start as **Pending**, become **Syncing**, and end as **Failed** or **Synced**. The repository stores the attempt count, last attempt time, last error if present, and the stub’s returned ID after success. On startup, an interrupted **Syncing** visit returns to **Pending** and can be retried.

## Scope and limitations

Records are stored locally on the device or in the browser used for QA. The sync flow makes no network requests and does not check or infer connectivity. **Synced** means only that the deterministic local stub accepted the visit. The visit list is limited to the current day. A production version would use an API with server-side idempotency and connectivity-aware retries with exponential backoff.

## How Codex was used

Codex wrote the initial data model, local storage layer, tests, Flutter scaffold, and documentation, and reviewed retry and persistence behavior. agy redesigned the UI and design system (`design.md`, theme, both screens, and widgets), verified the build and tests, and recorded the demo video.
