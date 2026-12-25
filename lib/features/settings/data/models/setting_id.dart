/// The pages of Settings: the ones a row opens, and the ones rows are on.
/// Their routes are in `setting_ui.dart`.
enum SettingsPage {
  readerSettings,
  epub,
  manga,
  dictionaryPopup,
  bothReaders,
  dictionaries,
  downloads,
  moreDictionaries,
  anki,
  wanikani,
  bookServers,
  navigationBar,
  backup,
  about,
}

/// Where a setting's row is: a section of the Settings page itself, or
/// [page].
enum SettingsPlace {
  reading,
  dictionary,
  connectedApps,
  appearance,
  general,
  aboutAndFeedback,
  readerSettings(SettingsPage.readerSettings),
  epub(SettingsPage.epub),
  manga(SettingsPage.manga),
  dictionaryPopup(SettingsPage.dictionaryPopup),
  bothReaders(SettingsPage.bothReaders),
  downloads(SettingsPage.downloads),
  backup(SettingsPage.backup);

  const SettingsPlace([this.page]);

  final SettingsPage? page;
}

/// What the search in Settings finds: every row of Settings and of the pages
/// that are a [SettingsPlace], in the order they are shown. The other pages
/// are found by the row that opens them. A row is tied to its id with a
/// `SettingAnchor`; `setting_catalog_test.dart` fails for a row without one.
/// The names are sent as telemetry, so never rename one.
enum SettingId {
  // Settings
  readerSettings(SettingsPlace.reading, opens: SettingsPage.readerSettings),
  pro(SettingsPlace.reading),
  manageDictionaries(
    SettingsPlace.dictionary,
    opens: SettingsPage.dictionaries,
  ),
  downloads(SettingsPlace.dictionary, opens: SettingsPage.downloads),
  hideEnglishHeadwords(SettingsPlace.dictionary),
  autoFocusSearch(SettingsPlace.dictionary),
  anki(SettingsPlace.connectedApps, opens: SettingsPage.anki),
  wanikani(SettingsPlace.connectedApps, opens: SettingsPage.wanikani),
  bookServers(SettingsPlace.connectedApps, opens: SettingsPage.bookServers),
  theme(SettingsPlace.appearance),
  pureBlack(SettingsPlace.appearance),
  colorTheme(SettingsPlace.appearance),
  libraryColumns(SettingsPlace.appearance),
  appLanguage(SettingsPlace.general),
  startupScreen(SettingsPlace.general),
  navigationBar(SettingsPlace.general, opens: SettingsPage.navigationBar),
  backupAndRestore(SettingsPlace.general, opens: SettingsPage.backup),
  lowRamMode(SettingsPlace.general),
  sendFeedback(SettingsPlace.aboutAndFeedback),
  rateMekuru(SettingsPlace.aboutAndFeedback),
  documentation(SettingsPlace.aboutAndFeedback),
  aboutMekuru(SettingsPlace.aboutAndFeedback, opens: SettingsPage.about),

  // Settings › Reader Settings
  epub(SettingsPlace.readerSettings, opens: SettingsPage.epub),
  manga(SettingsPlace.readerSettings, opens: SettingsPage.manga),
  dictionaryPopup(
    SettingsPlace.readerSettings,
    opens: SettingsPage.dictionaryPopup,
  ),
  bothReaders(SettingsPlace.readerSettings, opens: SettingsPage.bothReaders),

  // Reader Settings › EPUB
  fontSize(SettingsPlace.epub),
  font(SettingsPlace.epub),
  lineSpacing(SettingsPlace.epub),
  letterSpacing(SettingsPlace.epub),
  colorMode(SettingsPlace.epub),
  sepiaIntensity(SettingsPlace.epub),
  horizontalMargin(SettingsPlace.epub),
  verticalMargin(SettingsPlace.epub),
  scrollView(SettingsPlace.epub),
  splitVerticalText(SettingsPlace.epub),
  twoPages(SettingsPlace.epub),
  furigana(SettingsPlace.epub),
  smallKanaFurigana(SettingsPlace.epub),
  swipeSensitivity(SettingsPlace.epub),
  disableLinks(SettingsPlace.epub),

  // Reader Settings › Manga
  viewMode(SettingsPlace.manga),
  readingDirection(SettingsPlace.manga),
  detectSpreads(SettingsPlace.manga),
  mangaBackground(SettingsPlace.manga),
  whiteThreshold(SettingsPlace.manga),
  pageTurnEdgeZone(SettingsPlace.manga),
  customOcrServer(SettingsPlace.manga),
  debugWordOverlay(SettingsPlace.manga),

  // Reader Settings › Dictionary Popup
  lookupFontSize(SettingsPlace.dictionaryPopup),
  transparentLookup(SettingsPlace.dictionaryPopup),
  sentenceTranslation(SettingsPlace.dictionaryPopup),
  translationModel(SettingsPlace.dictionaryPopup),

  // Reader Settings › Both Readers
  keepScreenOn(SettingsPlace.bothReaders),
  animations(SettingsPlace.bothReaders),
  volumeButtons(SettingsPlace.bothReaders),

  // Downloads
  starterPack(SettingsPlace.downloads),
  jitendex(SettingsPlace.downloads),
  kanjidic(SettingsPlace.downloads),
  moreDictionaries(
    SettingsPlace.downloads,
    opens: SettingsPage.moreDictionaries,
  ),
  kanjiStrokeOrder(SettingsPlace.downloads),
  handwriting(SettingsPlace.downloads),
  wordFrequency(SettingsPlace.downloads),
  enhancedFurigana(SettingsPlace.downloads),
  wordAudio(SettingsPlace.downloads),
  wordAudioPack(SettingsPlace.downloads),
  standardTranslation(SettingsPlace.downloads),
  highQualityTranslation(SettingsPlace.downloads),
  mangaOcr(SettingsPlace.downloads),
  scannedBookReader(SettingsPlace.downloads),

  // Backup & Restore
  createBackup(SettingsPlace.backup),
  exportBackup(SettingsPlace.backup),
  autoBackupInterval(SettingsPlace.backup),
  importBackup(SettingsPlace.backup),
  exportFullBackup(SettingsPlace.backup),
  restoreFullBackup(SettingsPlace.backup);

  const SettingId(this.place, {this.opens});

  final SettingsPlace place;

  /// The page a tap on the row opens. Null for a setting, and for the rows
  /// that open something else (the Pro screen, a website).
  final SettingsPage? opens;
}
