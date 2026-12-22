---
paths:
  - "ios/**"
---

# iOS

- Keep Swift thin: channels go in `ios/Runner/AppDelegate.swift` and logic goes in Dart, where a unit test reaches it.
- **ONNX Runtime**: a version change moves the podspec and its SHA-256, the vendored wrapper in `ios/Vendor/onnxruntime-objc/` and both READMEs together. It needs an OCR check on a physical iPhone, because official builds of one version have differed in their Arm kernels. Without one, say that it is unchecked.
- **ML Kit** comes from a third-party repackaging (d-date/google-mlkit-swiftpm). On a version bump, compare its binaries with Google's own CocoaPods archives.
- Runner's `OTHER_LDFLAGS` needs `-ObjC -all_load` for ML Kit, and `$(inherited)` to keep the Pods' flags.
