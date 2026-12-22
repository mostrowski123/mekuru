---
paths:
  - "lib/features/dictionary/data/services/handwriting/**"
  - "lib/features/dictionary/presentation/widgets/{handwriting*,kanji_input}.dart"
  - "ios/Runner.xcodeproj/**"
  - "ios/Runner.xcworkspace/**"
  - "ios/Runner/MLKit*"
  - "android/app/proguard-rules.pro"
  - "integration_test/handwriting_model_test.dart"
  - "test/architecture/mlkit_bundle_test.dart"
---

# Handwriting (ML Kit Digital Ink)

Drawn kanji go through `google_mlkit_digital_ink_recognition`, wrapped in `MlKitHandwriting` (`ml_kit_handwriting.dart`). Tests replace it by overriding `handwritingRecognizerProvider`.

- **iOS source**: the plugin takes ML Kit through d-date/google-mlkit-swiftpm. Its binaries were checked against Google's CocoaPods archives (2026-12-08: identical code; arm64 simulator slices differ only in the platform byte). Recheck on a version bump.
- **iOS linking**: Runner links with `-ObjC -all_load`, as the plugin's README asks: target-level `OTHER_LDFLAGS` with `$(inherited)`, so the Pods flags stay. A simulator run without `-all_load` passed too, and the flag does not change the binary's size (ML Kit's own code adds about 52 MB).
- **iOS resources**: Runner carries `MLKitDigitalInkRecognition_resource.bundle` from Google's pod, which SwiftPM does not copy into the app. The README beside it records the source and hashes; copy it again when google-mlkit-swiftpm moves.
- **Android**: R8 breaks ML Kit's internals unless `com.google.android.gms.internal.mlkit_vision_digital_ink.**` is kept (`android/app/proguard-rules.pro`). The release build crashed on the pad's first model check while debug and integration tests passed, so check handwriting changes on a release APK.
