---
paths:
  - "lib/core/database/**"
  - "lib/features/backup/**"
  - "lib/main.dart"
  - "android/app/src/**/backup/**"
  - "android/app/src/**/FullBackup*.kt"
  - "test/database_migration_test.dart"
  - "test/features/backup/**"
---

# Database, full backup and boot order

## Migrations (Drift)

- `lib/core/database/database_provider.dart` holds the schema version (`latestSchemaVersion`) and the tables. Migrations are cumulative `if (from < N) { … }` blocks in `MigrationStrategy.onUpgrade`.
- **Append-only**: add columns and tables, never drop or rename them on an existing version. Bump the version and add a new `if (from < N)` block. A careless edit breaks installed users' data, and there is no rollback.
- A `beforeOpen` repair pass (`_repairMissingColumns`) re-adds the v18/v20/v23-v27 columns, and `server_connections` columns added since, for installs that predate them. Repair-only, with no `onUpgrade` step: the v23 server-sync table and columns, v24 `dictionary_media` and `dictionary_metas.revision`, v25 `books.source_id`, v26 `books.manga_spread_shift`, v27 `is_favorite` on `books` and `collections`.
- In-memory test databases start at the latest schema and skip migrations. `test/database_migration_test.dart` runs real file-backed ones in `flutter test`; integration tests cover the rest.
- `PRAGMA foreign_keys` is **OFF** app-wide. Cascade deletes are enforced in repository code (e.g. collections); never rely on DB-level cascades.

## Full backup and restore

The archive is written and unpacked by a native job; a full restore swaps the database file at boot.

- **Android**: the Kotlin foreground service (`FullBackupJobService`, pure-JVM core under `android/.../backup/`) works from `<appSupport>/full_backup_job/` (`job.json`, `plan.jsonl`, `journal.jsonl`, `CANCELLED`, `result.json`). Dart only prepares and observes it.
- **iOS**: `DartFullBackupJob` replaces the service and runs inside the app with the wakelock held. `DartFullBackupJob.recover()` cleans up an interrupted job at launch.
- A restore ends with `restore_staging/EXTRACTED`. `applyStagedFullRestoreIfAny()` (`lib/features/backup/data/services/staged_full_restore.dart`) runs the fix-ups (`prepareStagedRestore` → `READY`; this is also where a manga linked from an outside folder becomes an ordinary one reading from `<dir>/pages/`), then renames into place `restore_staging/mekuru_db.sqlite`, `restore_staging/books/` and, when the archive had them, `restore_staging/unidic-lite/` (into the app **documents** dir) and `restore_staging/fonts/` (into app support).
- A staging dir with neither marker belongs to the job, or to a cancel in progress, and is never applied.
- `restore_staging/`, `restore_rollback/`, `full_backup_job/` and `*.trash` tombstones under app support belong to this machinery. Never delete a directory there in place: retire it to a tombstone first (`StagedFullRestore.retire` / `JobStore.retire`).

## Boot order (`_bootApp` in `lib/main.dart`)

- `applyStagedFullRestoreIfAny()` must stay the **first statement** (the Sentry app runner). Nothing may open the database, touch `books/`, load MeCab or load added fonts before it.
- `IosFullBackup.start()` must stay after it.
- `reanchorLibraryIfMovedAtBoot()` re-anchors `Books.filePath`, `Books.coverImagePath` and each manga cache's `imageDirPath`, because the iOS data container moves.
- **iOS never exits by itself** (it reads as a crash, also to App Review). `restartAppInProcess()` applies a finished full restore by running `_bootApp` again in the same process, after `appExitProvider` has closed the database. So anything added to the boot sequence must be safe to run twice in one process, and anything that writes into the library from this process (the OCR page loop) must be stopped when a restore starts (`pauseRunningIosOcr`).
