---
paths:
  - "ios/**"
  - "lib/core/platform/**"
  - "lib/shared/utils/app_routes.dart"
  - "lib/shared/widgets/glass_tab_bar.dart"
---

# iOS / native

## Project

- Scheme and configurations are `play` (`Debug-play` etc.); there is no `parallel` flavor on iOS. Deployment target 26.0: background downloads and scans need iOS 26's `BGContinuedProcessingTask`.
- Plugins come through Swift Package Manager. CocoaPods remains for `flutter_inappwebview_ios`, `workmanager_apple` and ONNX Runtime.
- **ONNX Runtime**: its own CocoaPods archives and GitHub repository went away in November 2026. `onnxruntime-c` comes from Microsoft's signed NuGet package through `ios/podspecs/onnxruntime-c.podspec.json` (pinned by SHA-256; `pod install` refuses any other bytes), and the wrapper `onnxruntime-objc` is vendored unmodified in `ios/Vendor/onnxruntime-objc/`. A version change updates both, their READMEs and the pin together, and needs an OCR check on a real iPhone: two official builds of one version already differed in their Arm kernels.

## Native code: `ios/Runner/AppDelegate.swift`

All app-level native code is here, as method channels. Logic stays in Dart, where it is unit-testable; Swift stays thin.

| Channel | Does | Dart side |
|-|-|-|
| `mekuru/ios_storage` | excludes re-downloadable data from backups | `lib/core/platform/ios_storage.dart` |
| `mekuru/vision_ocr` | Apple Vision text lines; `MangaOcrModel` and `NdlTextRecognizer`, thin ONNX Runtime wrappers | `manga-ocr.md` |
| `mekuru/ios_files` | `FilesBridge`: move a file out through the document picker, pick a zip, free space, download a picked folder's files still in iCloud | `lib/core/platform/icloud_files.dart` |
| `mekuru/network` | `isUnmetered`: not cellular, a hotspot or Low Data Mode | `isOnWifi()` in `network_status.dart` (on Android it uses the OCR plugin's Wi-Fi check) |
| `mekuru/background_work` | `BackgroundWorkBridge`: one `BGContinuedProcessingTask` while downloads or scans the user started are in progress | `lib/core/services/background_work.dart` |
| `mekuru/sandbox_refund` | testers' refund button on the Pro screen | `billing.md` |
| `mekuru/image_convert` | `toPng`: a dictionary image Flutter cannot decode on iOS (AVIF) as PNG at import. `decodeRgba`: an AVIF manga page or cover as RGBA through ImageIO | `image_convert.dart` (Android has `decodeRgba` in `MainActivity`, through libavif) |

Blocking image work (ImageIO, `UIImage`) runs on the serial `imageQueue`, never in `Task.detached`: the software AV1 decoder waits for threads of its own, and with one conversion per thread of Swift's pool none finished (a Jitendex import hung on every simulator, 2026-11-22).

## iPhone Duo

A build only fills the Duo's displays with the iOS 27.1 SDK or later, hence `runs-on: xcode-27` in the iOS workflows. `GlassNavigationShell` (in `MekuruApp`'s `builder`) moves the glass tab bar into the 84pt strip iOS reserves on the outer display and the inner display in landscape, and publishes it as `GlassVerticalBar`. Pushed screens stay out of the strip through `namedRoute`'s `VerticalBarInset`; a full-bleed screen joins `_fullBleedRoutes` in `app_routes.dart` and places its own content.
