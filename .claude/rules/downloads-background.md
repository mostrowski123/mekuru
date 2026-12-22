---
paths:
  - "lib/shared/downloads/**"
  - "lib/shared/widgets/{download_status,download_tile,mobile_data_dialog}.dart"
  - "lib/core/services/{background_work,download_to_file,http_transport,server_http_client}.dart"
  - "lib/core/utils/{install_folder,storage_full,zip_decode}.dart"
  - "lib/features/sync/**"
  - "lib/features/**/*download*.dart"
  - "lib/features/manga/data/services/ocr_background_worker.dart"
  - "lib/features/settings/data/services/ocr_server_config.dart"
  - "test/shared/downloads/**"
---

# Downloads and background work

## Downloads

- **`runDownload` with a `DownloadSpec`** (`lib/shared/downloads/download.dart`) runs every download. A new one is a new `DownloadKind` row, which says how much room it needs, whether it resumes and how it runs on iOS.
- `askNetwork()` gives the `NetworkConsent` it requires. A row asks and downloads in one call, `askThenDownload` (`lib/shared/widgets/mobile_data_dialog.dart`).
- A WorkManager download goes through `runWorkerDownload`, and what it recorded as failed is read only by `RecordedDownloadFailure.parse`.
- **A row** (Download, a spinner, Delete with its question) is a `DownloadTile` over a `DownloadTileNotifier` (`lib/shared/widgets/download_tile.dart`, `lib/shared/downloads/download_tile_state.dart`).
- **Outcomes** are held as `TileOutcome` or the error object and worded by the widget: `DownloadOutcomeText`, `dictionaryDownloadError` (`lib/shared/widgets/download_status.dart`).
- **An installed folder** (KanjiVG, UniDic-lite): `fillInstallFolder` (`lib/core/utils/install_folder.dart`) fills a folder beside it and swaps that in whole, so a failure keeps the install the user had. Its download first calls `clearInstallLeftovers` (a half unpack takes room the room check needs), and its Delete is `deleteInstallFolder`.
- Open a zip with `decodeZip` (`lib/core/utils/zip_decode.dart`); recognise a full disk with `isStorageFull` (`lib/core/utils/storage_full.dart`).

## WorkManager (Android)

All Dart jobs go through `ocrWorkerCallbackDispatcher` (`ocr_background_worker.dart`): remote OCR scans and every Komga/Kavita book download. Queued jobs look the callback up by name, so never rename or move it.

## Komga/Kavita book downloads

- Both platforms run the same Dart code (`server_download_work.dart`: http, https, a self-signed certificate the user accepted, resuming a partial file), on Android as a WorkManager job and on iOS in the app.
- The download's folder under `server_downloads/` carries its status, and `ServerDownloadNotifier` imports the finished book, at the next launch if it finished while the app was closed.
- On iOS a download the app was closed in the middle of is restarted from its partial file, with its request rebuilt from the connection, so no credentials are stored.
- A finished download keeps its job through the import (download 70% of the bar, import the rest), so a long PDF conversion finishes in the background too.

## Background work on iOS

- Downloads and OCR scans keep going after the user leaves the app through `BackgroundWork` (`lib/core/services/background_work.dart`): a `BGContinuedProcessingTask` with a system Live Activity. If iOS or the user ends it, downloads stop and scans pause.
- Dictionary downloads (`DictionaryDownloadService.downloadAndImportUrl`: catalog, JMdict/KANJIDIC/JPDB) run as such work too. A stop ends them at the next progress report and nothing is imported.
- No wakelock: the task keeps the app alive. Only full-backup jobs hold one.
- Work that dies with the app is restarted by the user; `resetInterruptedIosOcr()` cleans up at launch.
