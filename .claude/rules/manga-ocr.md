---
paths:
  - "lib/features/manga/data/services/**"
  - "lib/core/platform/image_convert.dart"
  - "packages/local_manga_ocr/**"
  - "ios/Runner/AppDelegate.swift"
  - "tools/prepare_ocr_manifest.py"
---

# On-device OCR and manga images

- **No GPL code on iOS.** `ComicGeometry.kt` and the detector parts of `MangaOcrEngine.kt` are ported from GPL comic-text-detector. Never port, translate or paraphrase them into Swift or shared Dart.
- **Never use NDLOCR-Lite's DEIM detector**: its weights derive from DINOv3, with no clear licence. Only its PARSeq text-line recognizer is cleared.
- Regenerate the OCR model `manifest.json` only with `tools/prepare_ocr_manifest.py`. A hand edit breaks the pinned hashes.
- After changing how AVIF is decoded, run `integration_test/avif_manga_test.dart` on an iOS simulator: CI runs it on Android only.
