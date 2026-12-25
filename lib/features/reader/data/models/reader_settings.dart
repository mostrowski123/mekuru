enum ReaderDirection { ltr, rtl }

ReaderDirection readerDirectionFromString(String? value) {
  return switch (value) {
    'ltr' => ReaderDirection.ltr,
    'rtl' => ReaderDirection.rtl,
    _ => ReaderDirection.rtl,
  };
}

extension ReaderDirectionStorage on ReaderDirection {
  String get storageValue => name;
}

/// A manga book's own page direction: the one picked in the reader
/// ([override]), else the one its file declares (EPUB, PDF text, ComicInfo).
/// Null follows the global manga setting.
ReaderDirection? mangaBookDirection(String? override, String? declared) =>
    ReaderDirection.values.asNameMap()[override ?? declared];

enum ColorMode { normal, sepia, dark }

ColorMode colorModeFromString(String? value) {
  return switch (value) {
    'sepia' => ColorMode.sepia,
    'dark' => ColorMode.dark,
    _ => ColorMode.normal,
  };
}

extension ColorModeStorage on ColorMode {
  String get storageValue => name;
}

/// Typeface for EPUB text. [book] keeps the fonts the EPUB's own CSS asks
/// for; [custom] is a font the user added ([ReaderSettings.customFontFile]).
enum ReaderFontFamily { book, mincho, gothic, custom }

ReaderFontFamily readerFontFamilyFromString(String? value) {
  return switch (value) {
    'mincho' => ReaderFontFamily.mincho,
    'gothic' => ReaderFontFamily.gothic,
    'custom' => ReaderFontFamily.custom,
    _ => ReaderFontFamily.book,
  };
}

extension ReaderFontFamilyStorage on ReaderFontFamily {
  String get storageValue => name;
}

enum FuriganaMode { hide, book, all, aboveLevel, wanikani }

FuriganaMode furiganaModeFromString(String? value) {
  return switch (value) {
    'hide' => FuriganaMode.hide,
    'all' => FuriganaMode.all,
    'aboveLevel' => FuriganaMode.aboveLevel,
    'wanikani' => FuriganaMode.wanikani,
    // Deliberately no 'off' case: versions <= 1.25.x persisted 'off' as a
    // hide-everything default most users never chose. Letting 'off' fall
    // through to `book` retroactively converts those installs with no
    // migration. Do not add an 'off' case.
    _ => FuriganaMode.book,
  };
}

extension FuriganaModeStorage on FuriganaMode {
  String get storageValue => name;
}

/// Manga page layout modes.
enum MangaViewMode { singlePage, twoPageSpread, scroll }

MangaViewMode mangaViewModeFromString(String? value) {
  return switch (value) {
    'twoPageSpread' => MangaViewMode.twoPageSpread,
    'scroll' => MangaViewMode.scroll,
    _ => MangaViewMode.singlePage,
  };
}

/// The view mode picked for one manga, or null while it follows the setting
/// for all manga.
MangaViewMode? mangaBookViewMode(String? stored) =>
    MangaViewMode.values.asNameMap()[stored];

extension MangaViewModeStorage on MangaViewMode {
  String get storageValue => name;
}

/// What the manga reader shows around the page: a flat colour, the page's
/// own edge colour ([auto]), or the page stretched and blurred ([blur]).
enum MangaBackground { black, gray, white, auto, blur }

MangaBackground mangaBackgroundFromString(String? value) =>
    MangaBackground.values.asNameMap()[value] ?? MangaBackground.black;

extension MangaBackgroundStorage on MangaBackground {
  String get storageValue => name;
}

/// The narrowest page area, in logical pixels, that shows two EPUB pages
/// side by side: tablets, unfolded foldables and phones held sideways are
/// that wide, a phone held upright is not.
const kEpubTwoPageMinWidth = 600.0;

/// [kEpubTwoPageMinWidth] while the EPUB reader may lay out two pages side
/// by side, else null: [twoPage] is off, or [scrollView] has no pages. The
/// page applies the width itself, to each size it lays out at
/// (`syncTwoPage()` in reader_bridge.js), and can still say no: a
/// fixed-layout book, or vertical text in a web view that cannot do it.
double? epubTwoPageMinWidth({
  required bool twoPage,
  required bool scrollView,
}) => twoPage && !scrollView ? kEpubTwoPageMinWidth : null;

/// What the volume buttons do while a reader is open. Android only: iOS
/// doesn't let apps take over the volume buttons.
enum VolumeKeyPageTurn {
  off,

  /// Volume down turns to the next page, volume up to the previous one.
  downNext,
  upNext,
}

VolumeKeyPageTurn volumeKeyPageTurnFromString(String? value) {
  return switch (value) {
    'off' => VolumeKeyPageTurn.off,
    'upNext' => VolumeKeyPageTurn.upNext,
    _ => VolumeKeyPageTurn.downNext,
  };
}

extension VolumeKeyPageTurnStorage on VolumeKeyPageTurn {
  String get storageValue => name;
}

/// Default width fraction reserved for page-turn taps on each device edge in
/// the manga reader.
const double kDefaultMangaPageTurnEdgeZoneWidthFraction = 0.15;

/// EPUB text size range offered by the font size sliders, one stop per point.
const double kMinReaderFontSize = 12;
const double kMaxReaderFontSize = 48;
const int kReaderFontSizeDivisions =
    (kMaxReaderFontSize - kMinReaderFontSize) ~/ 1;

/// EPUB line spacing the sliders offer, as a multiple of the font size, one
/// stop per tenth. The lowest stop, [kBookLineHeight], keeps the book's own.
const double kBookLineHeight = 1.0;
const double kMaxReaderLineHeight = 2.5;
const int kReaderLineHeightDivisions = 15;

/// Extra EPUB letter spacing the sliders offer, in em, one stop per 0.05.
/// Zero keeps the book's own.
const double kMaxReaderLetterSpacing = 0.25;
const int kReaderLetterSpacingDivisions = 5;

/// Minimum width fraction reserved for page-turn taps on each device edge in
/// the manga reader.
const double kMinMangaPageTurnEdgeZoneWidthFraction = 0.05;

/// Maximum width fraction reserved for page-turn taps on each device edge in
/// the manga reader.
const double kMaxMangaPageTurnEdgeZoneWidthFraction = 0.25;

double clampMangaPageTurnEdgeZoneWidthFraction(double value) {
  return value
      .clamp(
        kMinMangaPageTurnEdgeZoneWidthFraction,
        kMaxMangaPageTurnEdgeZoneWidthFraction,
      )
      .toDouble();
}

double mangaCenterTapZoneWidthFromEdgeZoneWidth(double edgeZoneWidthFraction) {
  final clampedEdgeZoneWidth = clampMangaPageTurnEdgeZoneWidthFraction(
    edgeZoneWidthFraction,
  );
  return 1.0 - (clampedEdgeZoneWidth * 2);
}

/// Reader display and interaction preferences.
class ReaderSettings {
  final double fontSize;
  final ReaderFontFamily fontFamily;

  /// File name in the fonts folder of the font the user added, used while
  /// [fontFamily] is [ReaderFontFamily.custom]. A name only: the folder
  /// moves with the app container on iOS.
  final String? customFontFile;

  final bool verticalText;

  /// When true, vertical text is laid out in two stacked blocks per page
  /// (top and bottom rows, like newspaper 段組) instead of full-height lines.
  /// Only takes effect while [verticalText] is enabled.
  final bool splitVerticalText;

  /// When true, EPUB chapters are one strip the reader slides through
  /// (sideways for vertical text, up and down for horizontal text) instead
  /// of turning pages. Global, like [splitVerticalText].
  final bool scrollView;

  final ReaderDirection readingDirection;
  final int horizontalPadding;
  final int verticalPadding;

  /// EPUB line spacing as a multiple of the font size, or [kBookLineHeight]
  /// for the book's own. Global, like the font size.
  final double lineHeight;

  /// Extra space between EPUB characters, in em; zero keeps the book's own.
  final double letterSpacing;

  /// Swipe sensitivity as a fraction of screen dimension (0.01–0.20).
  /// Lower values require less finger movement to trigger a swipe.
  final double swipeSensitivity;

  /// Width fraction reserved for page-turn taps on each device edge in the
  /// manga reader.
  final double mangaPageTurnEdgeZoneWidthFraction;

  final ColorMode colorMode;
  final bool keepScreenOn;

  /// Sepia warmth level (0.0 = almost white, 1.0 = full sepia). Only used
  /// when [colorMode] is [ColorMode.sepia].
  final double sepiaIntensity;

  /// When true, hyperlinks in the EPUB are disabled — tapping linked text
  /// triggers a dictionary lookup instead of navigating. Links are always
  /// styled blue regardless of this setting.
  final bool disableLinks;

  /// When true, a book's own furigana written in full-size kana (an older
  /// printing style, 合宿 as がつしゆく) is shown with its small kana, where
  /// MeCab's reading of the word agrees. The book file is not changed.
  final bool smallKanaFurigana;

  /// Controls whether and how furigana is rendered above kanji in the reader.
  ///
  /// - [FuriganaMode.hide]: hide all furigana, including EPUB-authored ruby.
  /// - [FuriganaMode.book]: show EPUB-authored ruby only; never generate.
  /// - [FuriganaMode.all]: show EPUB-authored ruby and generate ruby (via
  ///   MeCab) for kanji that lack it.
  /// - [FuriganaMode.aboveLevel]: like [FuriganaMode.all], but only words
  ///   containing at least one kanji harder than [furiganaJlptLevel] are
  ///   annotated.
  /// - [FuriganaMode.wanikani]: like [FuriganaMode.all], but only words
  ///   containing at least one kanji the linked WaniKani account has not
  ///   reached [furiganaWanikaniMinStage] on are annotated.
  final FuriganaMode furiganaMode;

  /// JLPT threshold for [FuriganaMode.aboveLevel]: 5 (N5) … 1 (N1). Words
  /// whose kanji are all at or below this level render without generated
  /// furigana. Global — not per book.
  final int furiganaJlptLevel;

  /// WaniKani SRS-stage threshold for [FuriganaMode.wanikani]: a kanji counts
  /// as known once its assignment reaches this stage (1 Apprentice … 5 Guru,
  /// 7 Master, 8 Enlightened, 9 Burned). Global — not per book.
  final int furiganaWanikaniMinStage;

  /// Screen brightness override (0.0–1.0) applied while a reader is open.
  /// `null` means follow the system brightness.
  final double? brightness;

  /// Manga: page layout mode (single page, two-page spread, or scroll) of
  /// books without their own.
  final MangaViewMode mangaViewMode;

  /// Manga: reading direction for page turns and spread ordering, of books
  /// without their own.
  final ReaderDirection mangaReadingDirection;

  /// Manga: whether pages are cropped to their detected content bounds
  /// (Pro feature).
  final bool mangaAutoCrop;

  /// Manga: whether the lookup sheet uses a transparent background.
  final bool mangaTransparentLookup;

  /// Manga: whether Spread view shows wide pages on their own. Off, only
  /// pages declared as double pages stand alone.
  final bool mangaDetectSpreads;

  /// Manga: what is shown around the page.
  final MangaBackground mangaBackground;

  /// Whether reader transitions animate: manga page turns and the lookup
  /// sheet in both readers. Disable for e-reader (e-ink) displays, where
  /// transitions ghost.
  final bool readerAnimations;

  /// Two EPUB pages side by side where the screen is wide enough, see
  /// [epubTwoPageMinWidth]. Off unless the reader switches it on.
  final bool epubTwoPage;

  /// Whether and which way the volume buttons turn pages in both readers.
  final VolumeKeyPageTurn volumeKeyPageTurn;

  const ReaderSettings({
    this.fontSize = 18,
    this.fontFamily = ReaderFontFamily.book,
    this.customFontFile,
    this.verticalText = true,
    this.splitVerticalText = false,
    this.scrollView = false,
    this.readingDirection = ReaderDirection.rtl,
    this.horizontalPadding = 28,
    this.verticalPadding = 28,
    this.lineHeight = kBookLineHeight,
    this.letterSpacing = 0,
    this.swipeSensitivity = 0.05,
    this.mangaPageTurnEdgeZoneWidthFraction =
        kDefaultMangaPageTurnEdgeZoneWidthFraction,
    this.colorMode = ColorMode.normal,
    this.keepScreenOn = false,
    this.sepiaIntensity = 0.5,
    this.disableLinks = false,
    this.smallKanaFurigana = false,
    this.furiganaMode = FuriganaMode.book,
    this.furiganaJlptLevel = 3,
    this.furiganaWanikaniMinStage = 9,
    this.brightness,
    this.mangaViewMode = MangaViewMode.singlePage,
    this.mangaReadingDirection = ReaderDirection.rtl,
    this.mangaAutoCrop = false,
    this.mangaTransparentLookup = true,
    this.mangaDetectSpreads = true,
    this.mangaBackground = MangaBackground.black,
    this.readerAnimations = true,
    this.epubTwoPage = false,
    this.volumeKeyPageTurn = VolumeKeyPageTurn.downNext,
  });

  ReaderSettings copyWith({
    double? fontSize,
    ReaderFontFamily? fontFamily,
    String? customFontFile,
    bool clearCustomFontFile = false,
    bool? verticalText,
    bool? splitVerticalText,
    bool? scrollView,
    ReaderDirection? readingDirection,
    int? horizontalPadding,
    int? verticalPadding,
    double? lineHeight,
    double? letterSpacing,
    double? swipeSensitivity,
    double? mangaPageTurnEdgeZoneWidthFraction,
    ColorMode? colorMode,
    bool? keepScreenOn,
    double? sepiaIntensity,
    bool? disableLinks,
    bool? smallKanaFurigana,
    FuriganaMode? furiganaMode,
    int? furiganaJlptLevel,
    int? furiganaWanikaniMinStage,
    double? brightness,
    bool clearBrightness = false,
    MangaViewMode? mangaViewMode,
    ReaderDirection? mangaReadingDirection,
    bool? mangaAutoCrop,
    bool? mangaTransparentLookup,
    bool? mangaDetectSpreads,
    MangaBackground? mangaBackground,
    bool? readerAnimations,
    bool? epubTwoPage,
    VolumeKeyPageTurn? volumeKeyPageTurn,
  }) {
    return ReaderSettings(
      fontSize: fontSize ?? this.fontSize,
      fontFamily: fontFamily ?? this.fontFamily,
      customFontFile: clearCustomFontFile
          ? null
          : (customFontFile ?? this.customFontFile),
      verticalText: verticalText ?? this.verticalText,
      splitVerticalText: splitVerticalText ?? this.splitVerticalText,
      scrollView: scrollView ?? this.scrollView,
      readingDirection: readingDirection ?? this.readingDirection,
      horizontalPadding: horizontalPadding ?? this.horizontalPadding,
      verticalPadding: verticalPadding ?? this.verticalPadding,
      lineHeight: lineHeight ?? this.lineHeight,
      letterSpacing: letterSpacing ?? this.letterSpacing,
      swipeSensitivity: swipeSensitivity ?? this.swipeSensitivity,
      mangaPageTurnEdgeZoneWidthFraction:
          mangaPageTurnEdgeZoneWidthFraction ??
          this.mangaPageTurnEdgeZoneWidthFraction,
      colorMode: colorMode ?? this.colorMode,
      keepScreenOn: keepScreenOn ?? this.keepScreenOn,
      sepiaIntensity: sepiaIntensity ?? this.sepiaIntensity,
      disableLinks: disableLinks ?? this.disableLinks,
      smallKanaFurigana: smallKanaFurigana ?? this.smallKanaFurigana,
      furiganaMode: furiganaMode ?? this.furiganaMode,
      furiganaJlptLevel: furiganaJlptLevel ?? this.furiganaJlptLevel,
      furiganaWanikaniMinStage:
          furiganaWanikaniMinStage ?? this.furiganaWanikaniMinStage,
      brightness: clearBrightness ? null : (brightness ?? this.brightness),
      mangaViewMode: mangaViewMode ?? this.mangaViewMode,
      mangaReadingDirection:
          mangaReadingDirection ?? this.mangaReadingDirection,
      mangaAutoCrop: mangaAutoCrop ?? this.mangaAutoCrop,
      mangaTransparentLookup:
          mangaTransparentLookup ?? this.mangaTransparentLookup,
      mangaDetectSpreads: mangaDetectSpreads ?? this.mangaDetectSpreads,
      mangaBackground: mangaBackground ?? this.mangaBackground,
      readerAnimations: readerAnimations ?? this.readerAnimations,
      epubTwoPage: epubTwoPage ?? this.epubTwoPage,
      volumeKeyPageTurn: volumeKeyPageTurn ?? this.volumeKeyPageTurn,
    );
  }
}
