---
paths:
  - "lib/features/manga/**"
  - "lib/core/platform/image_convert.dart"
  - "packages/local_manga_ocr/**"
  - "tools/{prepare_ocr_manifest,manga109_ocr_benchmark,make_ocr_sample_page}.py"
  - "integration_test/avif_manga_test.dart"
  - "test/features/manga/**"
---

# Manga pages and on-device OCR

## Pages

- Page data is read through `MangaCacheStore.read` and `readEncoded` (`manga_cache_store.dart`), which throw `MangaPagesUnavailable.pagesMissing` when it is gone.
- A manga page slides only while Animations is on. Jumps, swipes included, are instant when it is off, so e-ink screens work.
- **AVIF pages** are stored and read as they are. Flutter's engine decodes AVIF only on Android 12+ (through `ImageDecoder`). Everywhere else `decodeWithAvifFallback` (`lib/core/platform/image_convert.dart`) has the platform decode it to RGBA through the `mekuru/image_convert` channel: ImageIO on iOS, AOMedia's libavif (`org.aomedia.avif.android:avif`, in `Avif.kt`) on Android 7-11. OCR's `MangaImageSource` falls back to the same `Avif.kt` when `BitmapRegionDecoder` refuses a page. libavif's JNI fills `AvifDecoder.Info` by name; its AAR ships the keep rules for that.
- Show local page and cover files with `fileImage()`, not `Image.file`, or AVIF breaks on iOS and Android 7-11.
- `integration_test/avif_manga_test.dart` covers import and display. No CI workflow runs it, and Android 12+ exercises only the engine path, so run it on an Android 11 (or older) emulator and an iOS simulator after touching this.

## OCR on Android (`packages/local_manga_ocr`)

- Kotlin + JNI: an OpenCV DNN detector and an onnxruntime recognizer, with manga-ocr-base weights downloaded at runtime.
- Scans run as plain WorkManager work (`OcrJobWorker`), **never a foreground service**: Play rejected 1.43.8 for OCR in a `mediaProcessing` FGS.
- **Test OCR changes on a `--release` build** before shipping a preview. R8 breaks classes built from JNI unless `packages/local_manga_ocr/android/consumer-rules.pro` keeps them (`ai.onnxruntime.**`, `org.opencv.**`; release-only SIGABRT in `OrtSession.getInputInfo`, 2026-09-11).
- JVM tests: `.\android\gradlew.bat -p android :local_manga_ocr:testDebugUnitTest` from PowerShell.
- Regenerate the model manifest only with `tools/prepare_ocr_manifest.py`.

## OCR on iOS: no GPL code

- **Never translate or paraphrase `ComicGeometry.kt` or the detector parts of `MangaOcrEngine.kt`** (ported from GPL comic-text-detector), and never download `comictextdetector.onnx` on iOS.
- Text is found with Apple Vision through the Swift `RecognizeTextRequest` (the older `VNRecognizeTextRequest` barely sees vertical Japanese), grouped into blocks by `vision_block_grouping.dart`, and read by manga-ocr per block when the optional model pack is installed (`manga_ocr_ios.dart`; Vision's own text otherwise).
- A block with a Vision line over 14 characters keeps Vision's text, because manga-ocr's 224x224 input cannot read it. In a book imported from a PDF with the NDL model installed, NDL reads those lines instead.
- Scans always run in the app (`determineOcrTaskExecutionMode` is always foreground on iOS).

## NDL text-line model

- Books imported from a PDF (`MokuroBook.fromPdf`) can also use NDLOCR-Lite's PARSeq text-line recognizer (National Diet Library, CC BY 4.0) when it is installed; Tadoku free books require it. **Not its DEIM detector**: those weights derive from DINOv3 with no clear licence.
- It is an optional download outside the manga-ocr pack (`ndl_text_model.dart`, pinned to one ndl-lab/ndlocr-lite commit), passed to a job as `OcrJobSpec.ndlModelDir`. Blocks with a line over 14 times its thickness are then read line by line, long lines by NDL.

## Twins: change both together

- `manga_ocr_algorithms.dart` and the app's own `OcrAlgorithms.kt` share test vectors.
- `ndl_ocr_algorithms.dart` and `NdlAlgorithms.kt` are tied by `ndl_vectors.json`.

Benchmarks: `tools/manga109_ocr_benchmark.py`. Its data stays under the gitignored `example/`; Manga109-s may not be redistributed.
