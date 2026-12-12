import 'package:mekuru/features/reader/data/models/reader_settings.dart';

/// Whether a book's language is one written vertically: Japanese, Chinese or
/// Korean. Decides only how a book first opens. The reader can turn any book
/// vertical, since the language a book names is often wrong: Calibre writes
/// English on a Japanese book that names none.
/// Returns `true` for `null` language (legacy books assumed Japanese).
bool bookLanguageIsCjk(String? language) {
  if (language == null) return true;
  final lang = language.toLowerCase();
  return lang == 'ja' || lang == 'zh' || lang == 'ko';
}

/// Whether a book's natural reading direction is RTL.
///
/// Uses the explicit `page-progression-direction` from the EPUB spine first,
/// then falls back to language-based defaults (Japanese → RTL, others → LTR).
/// Returns `true` for `null` language (legacy books assumed Japanese).
bool bookIsNaturallyRtl({String? language, String? pageProgressionDirection}) {
  if (pageProgressionDirection == 'rtl') return true;
  if (pageProgressionDirection == 'ltr') return false;

  if (language == null) return true;
  return language.toLowerCase() == 'ja';
}

/// Returns the default [ReaderDirection] for a book when first opened.
ReaderDirection defaultReaderDirection({
  String? language,
  String? pageProgressionDirection,
}) {
  return bookIsNaturallyRtl(
        language: language,
        pageProgressionDirection: pageProgressionDirection,
      )
      ? ReaderDirection.rtl
      : ReaderDirection.ltr;
}

/// Whether a book's own styling sets its text vertically.
///
/// The `primary-writing-mode` OPF metadata decides when present. Otherwise
/// [hasVerticalCss], whether any of the EPUB's stylesheets declare a vertical
/// `writing-mode` (sniffed at import), does: true vertical books
/// (Aozora-style) always declare vertical-rl in CSS, horizontally made ones
/// (e.g. Calibre conversions) never do. `null` [hasVerticalCss] means the
/// book was imported before sniffing existed, and the legacy heuristic
/// (vertical when naturally RTL) applies. Never true for a language that has
/// no vertical text.
bool bookStyledVertical({
  String? language,
  String? pageProgressionDirection,
  String? primaryWritingMode,
  bool? hasVerticalCss,
}) {
  if (!bookLanguageIsCjk(language)) return false;
  if (primaryWritingMode != null) {
    return primaryWritingMode.contains('vertical');
  }
  if (hasVerticalCss != null) return hasVerticalCss;
  return bookIsNaturallyRtl(
    language: language,
    pageProgressionDirection: pageProgressionDirection,
  );
}

/// Returns the default vertical text setting for a book when first opened:
/// how the book is styled ([bookStyledVertical]), or vertical anyway when
/// its spine declares `page-progression-direction="rtl"` and it has no
/// writing-mode metadata.
bool defaultVerticalText({
  String? language,
  String? pageProgressionDirection,
  String? primaryWritingMode,
  bool? hasVerticalCss,
}) =>
    bookStyledVertical(
      language: language,
      pageProgressionDirection: pageProgressionDirection,
      primaryWritingMode: primaryWritingMode,
      hasVerticalCss: hasVerticalCss,
    ) ||
    (bookLanguageIsCjk(language) &&
        primaryWritingMode == null &&
        pageProgressionDirection == 'rtl');

/// A writing mode the reader gives a book's text in place of its own.
enum WritingModeOverride {
  horizontal('horizontal-tb'),
  vertical('vertical-rl');

  const WritingModeOverride(this.css);

  /// The CSS `writing-mode` value.
  final String css;
}

/// The writing mode the reader gives a book's text: horizontal when vertical
/// text is off, vertical when it is on for a book not styled vertical
/// ([bookStyledVertical]), and the book's own (null) otherwise.
WritingModeOverride? writingModeOverride({
  required bool verticalText,
  required bool styledVertical,
}) {
  if (!verticalText) return WritingModeOverride.horizontal;
  return styledVertical ? null : WritingModeOverride.vertical;
}
