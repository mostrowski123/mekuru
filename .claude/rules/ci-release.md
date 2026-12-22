---
paths:
  - ".github/**"
  - "scripts/**"
  - "site/build_site.py"
  - "lib/core/services/analytics_service.dart"
  - "test/architecture/{flutter_pin,test_shards,release_publish,analytics_gate,ci_coverage}_test.dart"
---

# CI and releases

- **Never declare a workflow fix done from inspection alone.** Read the failing run's stdout (`✓ Built …` lines name the real path), or push to a branch and watch CI. If you cannot verify, say so explicitly instead of asserting success.
- **Flutter is pinned**: `flutter-version` is the same in all seven workflows that set up Flutter (`test/architecture/flutter_pin_test.dart`). A new stable can break the build (3.50.0 failed every job on 2026-11-14), so move the pin only after analyze, `flutter test` and a release build pass on that version locally, and change all seven at once.
- **Unit test shards** (`checks.yml`, `build-pr.yml`): `scripts/unit_test_shard.sh` gives each `matrix.shard` its share of the test files. The list must count up from 0, or part of the suite never runs.
- **Official builds**: Firebase Analytics starts off on both platforms (`AndroidManifest.xml`, `Info.plist`). `AnalyticsService` turns it on only on real devices, in builds that pass `--dart-define=OFFICIAL_BUILD=true` (`build-release.yml`, `release-ios.yml`). A new release build step must pass that define too.
- **Sentry environments**: `play-store`, `sideload`, `sideload-parallel`, `ios` (every iOS release install, TestFlight or App Store), `debug`. CI test builds get an empty DSN.
- **Changelog**: `site/build_site.py` publishes `feat`/`fix`/`perf`/`l10n` subjects under the version bump that follows them, and leaves out the `INTERNAL_SCOPES` such as `telemetry`, `ci` and `test`.

## Versioning

- `version:` in `pubspec.yaml` is the one marketing version for both stores: Android `versionName` and iOS `CFBundleShortVersionString` both come from it. Never pass `--build-name` or set `MARKETING_VERSION` for Runner. iOS releases less often, so its App Store versions skip numbers; Apple only wants each one higher than the last approved.
- Build numbers are per platform and unrelated: Android uses `PLAY_VERSION_CODE_FLOOR + run_number`, iOS the `release-ios.yml` run number.
- Once a version is approved on the App Store, TestFlight rejects further builds with that version string, so `version:` must have moved on before the next `release-ios.yml` run.
- App Store Connect does not check that its version record matches the attached build on iOS (the store shows the record's string). Keep them equal by hand: rename the draft, not the build.

## Android: `build-release.yml`

- Produces the Play artifact and a second `parallel` flavor APK (`--dart-define=PARALLEL_BUILD=true`, side-by-side install for testers). The tests and the two flavors run as parallel jobs, and `release` publishes when all have passed. Run by hand from another branch it publishes nothing, so a change to it can be tried there.
- `scripts/verify_native_libs.py` gates every artifact: it asserts that the MeCab native libs made it into the build.
- **The AAB output path includes the flavor**: `build/app/outputs/bundle/<flavor>Release/app-<flavor>-release.aab`, e.g. `bundle/playRelease/app-play-release.aab`. APKs are flat (`flutter-apk/app-<flavor>-release.apk`). When you change the flavor flag, update every `bundle/...` path in the workflow (verify, the artifact upload and the `release` job's check, GitHub Release `files:`, Play upload `releaseFiles:`).

## iOS

- `build-ios-pr.yml`: a release build without signing for every PR that touches `lib/`, `ios/`, `assets/`, `packages/` or `pubspec.*`, plus a check that the MeCab and sqlite frameworks are in `Runner.app`.
- `integration-ios.yml`: simulator tests through `scripts/run_integration_tests.sh` (one build for all files).
- `release-ios.yml`: TestFlight, after every green `integration-ios.yml` push run on main. It writes What to Test from the feat/fix/perf/l10n commits since the last `testflight-*` tag and submits the build to the external group for Beta App Review, by Matt's design.
- **Signing**: the archive is unsigned, then every framework and the app are ad-hoc signed with `Runner.entitlements` before `xcodebuild -exportArchive` signs with a cloud-managed certificate. The export step re-signs only fully signed code and reads entitlements from the signature. The App Store Connect API key needs the Admin role.
- Both build jobs set `FIREBASE_ANALYTICS_WITHOUT_ADID`: there is no ATT prompt, so the ad-ID Analytics frameworks must not be in `Runner.app` (needs `firebase_analytics` >= 12.5).
- iOS workflows run on `xcode-27`: the iPhone Duo needs the iOS 27.1 SDK, and GitHub's `macos-latest` was still on Xcode 26.

## Actions cache

- **It is nearly full**: the repository's caches total about 9.5 GB of GitHub's 10 GB, and a new large one evicts others (a 5.4 GB emulator cache kept pushing the Gradle cache out, 2026-12-10). Release builds therefore only read the shared Gradle cache, as Gradle's read-only dependency cache, and keep the 244 MB that only a release downloads in a small cache of their own.
- `scripts/retry_downloads.sh` runs a release build again when it failed on a download.
- `prune-caches.yml` deletes a cache on main once a newer one of its kind exists (`scripts/prune_caches.sh`); GitHub would keep it for a week.
