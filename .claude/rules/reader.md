---
paths:
  - "assets/epub_viewer/**"
  - "tool/bridge_test/**"
  - "lib/features/reader/presentation/**"
---

# EPUB viewer

- `epub.js` is **vendored and modified**. Every change is marked `[MEKURU PATCH]`: read the marks near your edit, and port all of them if you re-vendor.
- The bridge test runs in desktop Chrome, so a green run says nothing about iOS (WKWebView). Check a change to these scripts there too, or leave it to `integration-ios.yml`.
- The bridge test compares handler names, not arguments. Change a message's arguments in the JavaScript and in Dart together.
- The seek bar and page statistics must read `_shownLayout` (`reader_screen.dart`), like taps and swipes do: the settings are ahead of the screen while a font or mode is being applied.
