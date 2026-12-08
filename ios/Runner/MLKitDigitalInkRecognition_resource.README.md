# MLKitDigitalInkRecognition_resource.bundle

Google ML Kit Digital Ink's resource bundle, which lists the handwriting
models ML Kit can download (`manifest.json`). The handwriting plugin takes ML
Kit through d-date/google-mlkit-swiftpm, and SwiftPM does not copy this
bundle into the app, so Runner carries it (Copy Bundle Resources).

It is copied unmodified from Google's CocoaPods archive of
MLKitDigitalInkRecognition 8.0.0, the ML Kit build that
google-mlkit-swiftpm 9.0.3 packages:
<https://dl.google.com/dl/cpdc/95473d50497208d4/MLKitDigitalInkRecognition-8.0.0.tar.gz>,
`Frameworks/MLKitDigitalInkRecognition.framework/MLKitDigitalInkRecognition_resource.bundle`.

| File | SHA-256 |
| --- | --- |
| `manifest.json` | `f2d2bb173e629b01b5702311b6a6708dcae8ba67d6c65955d0bf66e6dbf369e4` |
| `packmapping.pb` | `57c5a248613ff2c967e9f497080d09d10de39561926abe33286c3975bbb9731e` |

When `Package.resolved` moves google-mlkit-swiftpm, copy the bundle again
from the MLKitDigitalInkRecognition version it packages and update this file.
`test/architecture/mlkit_bundle_test.dart` fails until the version and the
hashes here match.
