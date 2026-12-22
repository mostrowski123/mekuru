---
paths:
  - "assets/epub_viewer/**"
  - "lib/features/reader/**"
  - "tool/bridge_test/**"
  - "integration_test/reader_*"
  - "test/features/reader/**"
---

# Reader / EPUB viewer

- `assets/epub_viewer/reader_bridge.js`: hand-written bridge that talks to Dart via `window.flutter_inappwebview.callHandler(...)`. Owns vertical text, margins, furigana injection and word tapping. Don't change its message protocol without updating the matching Dart handlers in the reader feature.
- `assets/epub_viewer/epub.js`: **vendored** epub.js, locally modified. Before editing it, search for `[MEKURU PATCH]`: those markers flag every place upstream behaviour is overridden (vertical-axis forcing, queue error handling, missing-manifest-entry skipping, etc.). Don't re-vendor without porting the patches.
- **Both engines**: these scripts run in WKWebView on iOS and in the Chromium WebView on Android. Verify a change on both.
- **Bridge test**: `node tool/bridge_test/run.mjs` runs `reader.html`, `epub.js` and `reader_bridge.js` in desktop Chrome with a stub for Dart, in a few seconds (`npm ci` in `tool/bridge_test` first). Run it after any change under `assets/epub_viewer/`, and add a check there before a device test when the browser can show the fault. It says nothing about WKWebView.
- **Page turns**: an EPUB page turns at once. There is no page-turn animation and no setting for one (both removed 2026-11-22; do not add them back).
- **Layout on screen**: while a font or reading mode is being applied, the viewer still has the old layout. Taps, swipes, keys, the seek bar and the page statistics read that layout (`_shownLayout` in `reader_screen.dart`), never the settings.
- **Scroll offsets**: Android's WebView keeps them in whole device pixels (2.625 to a CSS pixel on many phones), so page arithmetic must start from a page boundary, never from an offset added up turn by turn. Headless Chrome only behaves that way with `--force-device-scale-factor`, which the bridge test passes.
- **Resize while opening**: a rebuilt Android reader WebView is 0x0 when the book starts loading and is resized while it opens; epub.js clears every view on a resize. `Rendition.onResized` shows the last `display()` target again (`[MEKURU PATCH]`).
- **Replacing the viewer**: only through `ViewerSession.beginReplacement` (`lib/features/reader/presentation/viewer_session.dart`). The screen asks it; it does not decide.
- **Hrefs**: `decodeHref` (`lib/core/utils/xhtml.dart`; `epub.js` has its twin). A link that does not decode is read as its literal text.
