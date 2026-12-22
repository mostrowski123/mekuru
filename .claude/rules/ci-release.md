---
paths:
  - ".github/**"
  - "scripts/**"
---

# CI and releases

- **Never call a workflow fix done from reading it.** Confirm it from a run's log (`✓ Built …` lines name the real path), or say that you could not.
- `version:` in `pubspec.yaml` is the marketing version of both stores. Never pass `--build-name` or set `MARKETING_VERSION` for Runner.
- Once the App Store has approved a version, TestFlight rejects more builds of it, and `release-ios.yml` finds out only at the upload. `version:` must have moved on by then.
- The flavor is part of the bundle and mapping paths (`bundle/playRelease/app-play-release.aab`, `mapping/playRelease/`), but not of the APK folder. A flavor change means every such path in `build-release.yml`.
- iOS workflows stay on `xcode-27`: a build made with an SDK older than iOS 27.1 shows black bars on iPhone Duo.
- The App Store Connect API key needs the Admin role. A lesser one fails only at the export.
