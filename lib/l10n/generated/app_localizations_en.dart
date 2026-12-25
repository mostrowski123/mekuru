// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Mekuru';

  @override
  String get navLibrary => 'Library';

  @override
  String get navDictionary => 'Dictionary';

  @override
  String get navVocabulary => 'Vocabulary';

  @override
  String get navYou => 'You';

  @override
  String get navRecent => 'Recent';

  @override
  String get navStats => 'Stats';

  @override
  String get navFreeBooks => 'Free books';

  @override
  String get recentlyReadTitle => 'Recently read';

  @override
  String get recentlyReadEmpty => 'Books you open will appear here.';

  @override
  String recentlyReadDaysAgo({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: 'Yesterday',
      zero: 'Today',
    );
    return '$_temp0';
  }

  @override
  String get settingsNavBarTitle => 'Navigation bar';

  @override
  String get navBarEditorHint =>
      'Drag to reorder. Up to 5 tabs. Library is always shown. Hidden tabs open from Settings.';

  @override
  String get navBarLibraryNote => 'Always shown';

  @override
  String get navBarYouNote =>
      'With You and Settings both hidden, Settings is in Library\'s top bar.';

  @override
  String get settingsSectionHiddenTabs => 'Hidden tabs';

  @override
  String get commonHelp => 'Help';

  @override
  String get commonImport => 'Import';

  @override
  String get commonOpenNow => 'Open now';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClose => 'Close';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonDownload => 'Download';

  @override
  String get commonOpenDictionary => 'Open Dictionary';

  @override
  String get commonManageDictionaries => 'Manage Dictionaries';

  @override
  String get commonClearAll => 'Clear all';

  @override
  String get commonClearSearch => 'Clear search';

  @override
  String get commonBack => 'Back';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonOk => 'OK';

  @override
  String get commonDone => 'Done';

  @override
  String get commonUndo => 'Undo';

  @override
  String get commonUnlock => 'Unlock';

  @override
  String get commonOpenSettings => 'Open Settings';

  @override
  String get commonOpenDownloads => 'Open Downloads';

  @override
  String get commonGotIt => 'Got it';

  @override
  String get settingsInfoTooltip => 'What does this do?';

  @override
  String get commonNoFilePicker =>
      'This device has no file picker, so Mekuru can\'t open files from storage here.';

  @override
  String get commonPickedFileUnreadable =>
      'Mekuru couldn\'t read the file you picked. Try picking it again, or from a different app or folder.';

  @override
  String ankidroidAlreadyInDeck({required String deck}) {
    return 'Already in “$deck”';
  }

  @override
  String libraryBatchImportProgress({
    required int current,
    required int total,
  }) {
    return 'Importing $current of $total…';
  }

  @override
  String libraryImportedBooks({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Imported $count books',
      one: 'Imported $count book',
    );
    return '$_temp0';
  }

  @override
  String libraryImportPartial({required int succeeded, required int total}) {
    return 'Imported $succeeded of $total.';
  }

  @override
  String libraryImportFailedFile({
    required String file,
    required String reason,
  }) {
    return 'Couldn\'t import $file: $reason';
  }

  @override
  String get libraryImportReasonPasswordProtected =>
      'This file is password-protected.';

  @override
  String get libraryImportReasonSolidRar =>
      'This RAR file uses solid compression from an older version of RAR, which Mekuru can\'t open. Re-pack the pages as a CBZ (ZIP) file and import that.';

  @override
  String get libraryImportReasonDamaged =>
      'The file is damaged or not in the expected format.';

  @override
  String get libraryImportReasonNoPages => 'No pages or images were found.';

  @override
  String libraryImportReasonImagesMissing({required String folder}) {
    return 'The page images weren\'t found. Put them in a folder named \"$folder\" next to this file.';
  }

  @override
  String get libraryImportReasonInICloud =>
      'Some of its files are still in iCloud and couldn\'t be downloaded. In the Files app, touch and hold the folder and tap Download Now, then import again.';

  @override
  String get libraryImportReasonUnsupported =>
      'This file type isn\'t supported.';

  @override
  String get libraryImportReasonDictionary =>
      'This is a dictionary, not a book. Import it in the Dictionary Manager.';

  @override
  String get libraryImportReasonBackup =>
      'This is a Mekuru backup, not a book. Restore it from Backup & Restore in Settings.';

  @override
  String get libraryImportReasonUnreadable => 'The file couldn\'t be read.';

  @override
  String get libraryImportReasonUnknown => 'Something went wrong.';

  @override
  String librarySortTooltip({required String label}) {
    return 'Sort: $label';
  }

  @override
  String get libraryEmptyTitle => 'Your library is ready for its first book';

  @override
  String get libraryEmptySubtitle =>
      'Import something to read, install a dictionary, and you will be ready to save words in a few minutes.';

  @override
  String get libraryFreeBooksLink => 'Browse free books';

  @override
  String get libraryImportEpub => 'Import EPUB';

  @override
  String get libraryImportManga => 'Import Manga';

  @override
  String get libraryGetDictionaries => 'Get Dictionaries';

  @override
  String get libraryContinueReading => 'Continue reading';

  @override
  String get libraryRestoreBackup => 'Restore Backup';

  @override
  String get librarySupportedMediaTitle => 'Supported Media';

  @override
  String get libraryEpubBooksTitle => 'EPUB Books';

  @override
  String get libraryEpubBooksDescription =>
      'Standard .epub files are supported. Tap the + button and select \"Import EPUB\" to add one from your device.';

  @override
  String get libraryMokuroTitle => 'Mokuro Manga';

  @override
  String get libraryMokuroDescription =>
      'Import manga by selecting a folder, then choosing a .mokuro or .html file. The page images are loaded from a sibling folder with the same name.';

  @override
  String get libraryMokuroFormatDescription =>
      'The .mokuro file is generated by the mokuro tool, which runs OCR on manga pages to extract Japanese text.';

  @override
  String get libraryLearnHowToCreateMokuroFiles =>
      'Learn how to create .mokuro files';

  @override
  String get librarySortBy => 'Sort by';

  @override
  String get librarySortDateImported => 'Date imported';

  @override
  String get librarySortRecentlyRead => 'Recently read';

  @override
  String get librarySortAlphabetical => 'Alphabetical';

  @override
  String get libraryImportTitle => 'Import';

  @override
  String get libraryImportEpubSubtitle => 'Import an EPUB file';

  @override
  String get libraryLargeImportWarnTitle => 'Large Book';

  @override
  String libraryLargeImportWarnBody({required int sizeMb}) {
    return 'The largest selected book is $sizeMb MB. This device has limited memory, so very large books may fail to open in the reader. Import anyway?';
  }

  @override
  String get libraryLargeImportWarnAction => 'Import Anyway';

  @override
  String get libraryFileNameTooLong =>
      'A file name is too long to open. Rename the file to something shorter and try again.';

  @override
  String get libraryImportMangaSubtitle =>
      'Choose a manga archive or Mokuro folder';

  @override
  String get libraryImportPdf => 'Import PDF';

  @override
  String get libraryImportPdfSubtitle => 'Import a PDF file';

  @override
  String get pdfScannedTitle => 'This PDF looks like a scan';

  @override
  String pdfScannedBody({required String title}) {
    return 'Mekuru can\'t find text to read in \"$title\": its pages are pictures, as in a scan, so its words can\'t be tapped yet. You can still read it page by page.\n\nPDFs made from text, like most ebooks, work right away. For scans, OCR (a Pro feature) can recognize the text and make words tappable.';
  }

  @override
  String libraryImportFromServer({required String serverName}) {
    return 'Download from $serverName';
  }

  @override
  String get libraryImportMangaTitle => 'Import Manga';

  @override
  String get libraryImportMangaDescription =>
      'Choose whether you want to import a manga archive (CBZ, CBR, ZIP or RAR) or a Mokuro-exported folder.';

  @override
  String get libraryImportMokuroFolder => 'Mokuro folder';

  @override
  String get libraryImportMokuroFolderSubtitle =>
      'Choose a folder with .mokuro or .html files and their images folders or archives. Subfolders are searched too.';

  @override
  String get libraryWhatIsMokuro => 'What is Mokuro?';

  @override
  String get libraryImportCbzArchive => 'Manga archive';

  @override
  String get libraryImportCbzArchiveSubtitle =>
      'Import a .cbz, .cbr, .zip or .rar file of manga pages';

  @override
  String get libraryImportedWithoutOcrMessage =>
      'Imported without OCR. To get text overlays, import external OCR output (e.g. .mokuro).';

  @override
  String get libraryCouldNotOpenMokuroProjectPage =>
      'Could not open the Mokuro project page.';

  @override
  String get libraryNoMangaManifestFound =>
      'No .mokuro or .html files found in the selected folder or its subfolders.';

  @override
  String get librarySelectedFolder => 'Selected folder';

  @override
  String libraryMangaFilesFound({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count manga files found',
      one: '$count manga file found',
    );
    return '$_temp0';
  }

  @override
  String get dictionarySearchHint => 'Search in kanji, kana, or romaji...';

  @override
  String get dictionaryNoDictionariesTitle => 'No dictionaries imported';

  @override
  String get dictionaryNoDictionariesSubtitle =>
      'Install the starter pack or import your own Yomitan dictionaries to start searching.';

  @override
  String get dictionaryRecommendedStarterPack => 'Recommended starter pack';

  @override
  String get dictionaryNoEnabledTitle => 'Your dictionaries are turned off';

  @override
  String get dictionaryNoEnabledSubtitle =>
      'Enable at least one dictionary to make lookups work, or install the recommended starter pack.';

  @override
  String get dictionaryEnableDictionaries => 'Enable dictionaries';

  @override
  String get dictionaryStarterPack => 'Starter pack';

  @override
  String get dictionaryNoResultsFound => 'No results found.';

  @override
  String get dictionarySearchForAWord => 'Search for a word';

  @override
  String get dictionarySearchForAWordSubtitle =>
      'Type in kanji, hiragana, katakana, or romaji';

  @override
  String get dictionaryRecent => 'Recent';

  @override
  String dictionarySavedWord({required String expression}) {
    return 'Saved \"$expression\"';
  }

  @override
  String get dictionaryWordAlreadyExistsInVocab =>
      'Word already exists in vocab list';

  @override
  String dictionaryCopiedWord({required String expression}) {
    return 'Copied \"$expression\"';
  }

  @override
  String get dictionaryWordAlreadyExistsInAnki =>
      'Word already exists in default deck';

  @override
  String dictionaryAddedToAnki({required String expression}) {
    return 'Added \"$expression\" to Anki';
  }

  @override
  String dictionarySentToAnkiMobile({required String expression}) {
    return 'Sent \"$expression\" to AnkiMobile';
  }

  @override
  String get dictionaryCopyTooltip => 'Copy';

  @override
  String get dictionaryAlreadyInAnkiTooltip =>
      'Already in default Anki deck. Long press to add anyway';

  @override
  String get dictionaryCheckingAnkiTooltip => 'Checking default Anki deck';

  @override
  String dictionarySendToAnkiTooltip({required String app}) {
    return 'Send to $app';
  }

  @override
  String get dictionaryAlreadyInVocabTooltip => 'Already in vocab list';

  @override
  String get dictionarySaveToVocabularyTooltip => 'Save to Vocabulary';

  @override
  String get dictionaryVeryCommon => 'Very Common';

  @override
  String get dictionaryCommon => 'Common';

  @override
  String get dictionaryUncommon => 'Uncommon';

  @override
  String get dictionaryRare => 'Rare';

  @override
  String get dictionaryOnyomiLabel => 'Onyomi: ';

  @override
  String get dictionaryKunyomiLabel => 'Kunyomi: ';

  @override
  String dictionaryKanjiStrokeCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count strokes',
      one: '$count stroke',
    );
    return '$_temp0';
  }

  @override
  String get dictionaryAnimateStrokeOrderTooltip => 'Animate stroke order';

  @override
  String get vocabularySearchSavedWordsHint => 'Search saved words';

  @override
  String get vocabularyExportCsvTooltip => 'Export CSV';

  @override
  String get vocabularyEmptyTitle => 'No saved words yet';

  @override
  String get vocabularyEmptySubtitle =>
      'Save words from dictionary searches or while reading, and they will show up here with context.';

  @override
  String vocabularyNoMatches({required String query}) {
    return 'No matches for \"$query\"';
  }

  @override
  String get vocabularyNoMatchesSubtitle =>
      'Try the expression, reading, or part of a definition.';

  @override
  String vocabularySelectedCount({required int count}) {
    return '$count selected';
  }

  @override
  String get vocabularyDeselectAllTooltip => 'Deselect all';

  @override
  String get vocabularySelectAllTooltip => 'Select all';

  @override
  String get vocabularyExportSelectedTooltip => 'Export selected';

  @override
  String get vocabularyCsvExported => 'CSV exported';

  @override
  String get vocabularyNoDefinition => 'No definition';

  @override
  String get vocabularyContextLabel => 'Context:';

  @override
  String vocabularyAddedOn({required String date}) {
    return 'Added: $date';
  }

  @override
  String get vocabularyTabSaved => 'Saved';

  @override
  String get vocabularyTabLookedUp => 'Looked up';

  @override
  String get vocabularySearchLookedUpHint => 'Search looked-up words';

  @override
  String vocabularyLookedUpTimes({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Looked up $count times',
      one: 'Looked up once',
    );
    return '$_temp0';
  }

  @override
  String get vocabularySortMostLookedUp => 'Most looked up';

  @override
  String get vocabularyHistoryEmptyTitle => 'No lookups yet';

  @override
  String get vocabularyHistoryEmptySubtitle =>
      'Words you tap while reading are listed here, so you can find them again and save the ones you want to learn.';

  @override
  String get vocabularyClearHistory => 'Clear history';

  @override
  String get vocabularyClearHistoryBody =>
      'This removes every looked-up word from the list. Your saved words stay.';

  @override
  String vocabularyDeletedWord({required String expression}) {
    return 'Deleted \"$expression\"';
  }

  @override
  String ocrPagesProgress({required int completed, required int total}) {
    return '$completed/$total pages';
  }

  @override
  String ocrEtaSecondsRemaining({required int seconds}) {
    return '~${seconds}s remaining';
  }

  @override
  String ocrEtaMinutesRemaining({required int minutes}) {
    return '~$minutes min remaining';
  }

  @override
  String ocrEtaHoursMinutesRemaining({
    required int hours,
    required int minutes,
  }) {
    return '~${hours}h ${minutes}m remaining';
  }

  @override
  String get ocrPaused => 'OCR Paused';

  @override
  String get ocrComplete => 'OCR Complete';

  @override
  String get ocrFailed => 'OCR Failed';

  @override
  String get ocrTapForDetails => 'Tap for details';

  @override
  String get ocrCustomServerRequiredTitle => 'Custom OCR Server Required';

  @override
  String get ocrCustomServerRequiredBody =>
      'Remote manga OCR now uses your own server. Open Settings and add a custom OCR server URL plus the matching shared key.';

  @override
  String get ocrCustomServerKeyRequiredTitle => 'Custom Server Setup Required';

  @override
  String get ocrCustomServerKeyRequiredBody =>
      'Custom OCR servers require a shared key. Open Custom OCR Server settings and enter the same AUTH_API_KEY value configured on your server.';

  @override
  String get proTitle => 'Pro';

  @override
  String get proPurchaseConfirmed => 'Your purchase has been confirmed!';

  @override
  String get proUnlockOnceTitle => 'Unlock Pro once';

  @override
  String get proStatusUnlocked => 'Unlocked';

  @override
  String get proStatusLocked => 'Locked';

  @override
  String get proUnlockDescription =>
      'One-time purchase for reader power features.';

  @override
  String get proRestorePurchase => 'Restore Purchase';

  @override
  String get proFeatureAutoCropTitle => 'Auto-Crop';

  @override
  String get proFeatureAutoCropDescription =>
      'Trim empty manga page margins after a one-time setup per book.';

  @override
  String get proFeatureHighlightsTitle => 'Book Highlights';

  @override
  String get proFeatureHighlightsDescription =>
      'Save and review highlighted passages while reading EPUB books.';

  @override
  String get proFeatureLocalOcrTitle => 'On-device OCR';

  @override
  String get proFeatureLocalOcrDescription =>
      'Recognize manga text offline, on your phone, with kha-white\'s manga-ocr model and Comic Text Detector. This is heavy work: speed varies a lot from phone to phone, and it drains the battery. Test your device before you buy.';

  @override
  String get proFeatureLocalOcrDescriptionIos =>
      'Recognize manga text offline, on your device, with Apple\'s text recognition. Scans keep going after you leave Mekuru and pause if iOS stops them.';

  @override
  String get proFeatureCustomOcrTitle => 'Custom OCR Server';

  @override
  String get proFeatureCustomOcrDescription =>
      'Run remote manga OCR with your own server and shared key.';

  @override
  String get proServerRepo => 'Server Repo';

  @override
  String get proActiveTitle => 'You have Mekuru Pro';

  @override
  String get proActiveSubtitle =>
      'Your purchase is active on this device. All Pro features are unlocked.';

  @override
  String get proUnlock => 'Unlock Pro';

  @override
  String proUnlockWithPrice({required String price}) {
    return 'Unlock Pro $price';
  }

  @override
  String get downloadsTitle => 'Downloads';

  @override
  String get downloadsRecommendedStarterPackTitle => 'Recommended starter pack';

  @override
  String get downloadsRecommendedStarterPackSubtitle =>
      'Install Jitendex and word frequency data together for the fastest setup.';

  @override
  String get downloadsStarterPackJmdict => 'JMdict English';

  @override
  String get downloadsStarterPackWordFrequency => 'Word Frequency';

  @override
  String downloadsStarterPackMobileDataBody({required String size}) {
    return 'The dictionaries are about $size. You\'re on mobile data or a hotspot, so downloading them may use your data plan.';
  }

  @override
  String get downloadsInstallStarterPack => 'Install Starter Pack';

  @override
  String get downloadsSectionDictionaries => 'Dictionaries';

  @override
  String get downloadsSectionAssets => 'Assets';

  @override
  String downloadsDownloadingPercent({required int percent}) {
    return 'Downloading... $percent%';
  }

  @override
  String get downloadsImporting => 'Importing...';

  @override
  String get downloadsExtractingFiles => 'Extracting files...';

  @override
  String get downloadsJpdbAttribution =>
      'Word frequency data from JPDB (jpdb.io), distributed by Kuuuube.';

  @override
  String get commonListSeparator => ', ';

  @override
  String get downloadsEdrdgAttributionSuffix =>
      ' by the Electronic Dictionary Research and Development Group (EDRDG), licensed under CC BY-SA 4.0.';

  @override
  String get downloadsKanjiVgAttributionPrefix => 'Kanji stroke order data by ';

  @override
  String get downloadsKanjiVgAttributionSuffix =>
      ' (Ulrich Apel), licensed under CC BY-SA 3.0.';

  @override
  String get downloadsUniDicAttributionPrefix => 'Powered by ';

  @override
  String get downloadsUniDicAttributionSuffix =>
      ' (NINJAL), distributed under the BSD/GPL/LGPL triple license.';

  @override
  String get downloadsKanjiStrokeOrderTitle => 'Kanji Stroke Order';

  @override
  String downloadsKanjiStrokeOrderDownloaded({required int count}) {
    return '$count stroke order files downloaded';
  }

  @override
  String get downloadsKanjiStrokeOrderDescription =>
      'Download kanji stroke order data from KanjiVG';

  @override
  String downloadsKanjiStrokeOrderMobileDataBody({required String size}) {
    return 'The stroke order data is about $size. You\'re on mobile data or a hotspot, so downloading it may use your data plan.';
  }

  @override
  String get downloadsDeleteKanjiDataTooltip => 'Delete kanji data';

  @override
  String get downloadsDeleteKanjiDataTitle => 'Delete Kanji Data';

  @override
  String get downloadsDeleteKanjiDataBody =>
      'Delete all downloaded kanji stroke order files? You can re-download them later.';

  @override
  String get downloadsWordFrequencyDownloaded => 'Frequency data downloaded';

  @override
  String get downloadsWordFrequencyDescription =>
      'Download word frequency data for search ranking';

  @override
  String get downloadsDeleteFrequencyDataTooltip => 'Delete frequency data';

  @override
  String get downloadsDeleteFrequencyDataTitle => 'Delete Frequency Data';

  @override
  String get downloadsDeleteFrequencyDataBody =>
      'Delete word frequency data? Search results will no longer be ranked by frequency. You can re-download it later.';

  @override
  String get downloadsJmdictDownloaded =>
      'Japanese-English dictionary downloaded';

  @override
  String get downloadsJmdictDescription =>
      'Download Japanese-English dictionary';

  @override
  String get downloadsDeleteJmdictTooltip => 'Delete JMdict';

  @override
  String get downloadsChooseJmdictVariant => 'Choose JMdict variant';

  @override
  String get downloadsJmdictStandardSubtitle => 'Standard dictionary (~15 MB)';

  @override
  String get downloadsJmdictExamplesTitle => 'JMdict English with Examples';

  @override
  String get downloadsJmdictExamplesSubtitle =>
      'Includes example sentences (~18 MB)';

  @override
  String get downloadsDeleteJmdictTitle => 'Delete JMdict';

  @override
  String get downloadsDeleteJmdictBody =>
      'Delete JMdict and all its entries? You can re-download it later.';

  @override
  String get downloadsKanjidicDownloaded => 'Kanji dictionary downloaded';

  @override
  String get downloadsKanjidicDescription => 'Download kanji dictionary';

  @override
  String get downloadsDeleteKanjidicTooltip => 'Delete KANJIDIC';

  @override
  String get downloadsDeleteKanjidicTitle => 'Delete KANJIDIC';

  @override
  String get downloadsDeleteKanjidicBody =>
      'Delete KANJIDIC and all its entries? You can re-download it later.';

  @override
  String get downloadsEnhancedFuriganaTitle => 'Enhanced Furigana Dictionary';

  @override
  String get downloadsEnhancedFuriganaInstalled =>
      'Active. Restart the app if changes do not appear.';

  @override
  String get downloadsEnhancedFuriganaUseTitle => 'Use enhanced dictionary';

  @override
  String get downloadsEnhancedFuriganaUseSubtitle =>
      'This only affects reading accuracy — it does not show or hide furigana. Turn it off if tapping words stops working; the download is kept and you can re-enable it anytime. Restart the app to apply.';

  @override
  String get downloadsEnhancedFuriganaDescription =>
      'Improves reading accuracy for generated furigana and word lookups (~10,000 additional words). It does not turn furigana on or off. 45 MB download, 250 MB on disk.';

  @override
  String get downloadsEnhancedFuriganaRemoveTooltip =>
      'Remove enhanced dictionary';

  @override
  String downloadsEnhancedFuriganaDownloadingPercent({required int percent}) {
    return 'Downloading enhanced dictionary... $percent%';
  }

  @override
  String get downloadsEnhancedFuriganaExtracting => 'Extracting...';

  @override
  String get downloadsEnhancedFuriganaConfirmRemoveTitle =>
      'Remove enhanced dictionary?';

  @override
  String get downloadsEnhancedFuriganaConfirmRemoveBody =>
      'This frees ~250 MB of storage. On next launch the app will fall back to the bundled dictionary. You can re-download later from this screen.';

  @override
  String get commonClear => 'Clear';

  @override
  String get commonShow => 'Show';

  @override
  String get commonHide => 'Hide';

  @override
  String get commonSubmit => 'Submit';

  @override
  String get commonLoading => 'Loading...';

  @override
  String get commonError => 'Error';

  @override
  String get commonRestore => 'Restore';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionGeneral => 'General';

  @override
  String get settingsAppLanguageTitle => 'App Language';

  @override
  String settingsAppLanguageSystemValue({required String language}) {
    return 'System default ($language)';
  }

  @override
  String get settingsAppLanguageEnglish => 'English';

  @override
  String get settingsAppLanguageSpanish => 'Español';

  @override
  String get settingsAppLanguageIndonesian => 'Bahasa Indonesia';

  @override
  String get settingsAppLanguageJapanese => '日本語';

  @override
  String get settingsAppLanguageRussian => 'Русский';

  @override
  String get settingsAppLanguageSimplifiedChinese => '简体中文';

  @override
  String get settingsSectionAppearance => 'Appearance';

  @override
  String get settingsSectionDictionary => 'Dictionary';

  @override
  String get settingsSectionVocabularyExport => 'Vocabulary & Export';

  @override
  String get settingsSectionServerSync => 'Server sync';

  @override
  String get settingsServerSyncTitle => 'Book servers';

  @override
  String get settingsServerSyncSubtitle =>
      'Browse and sync with Komga or Kavita';

  @override
  String get settingsSectionPro => 'Pro';

  @override
  String get settingsSectionDownloads => 'Downloads';

  @override
  String get settingsSectionBackupRestore => 'Backup & Restore';

  @override
  String get settingsSectionAboutFeedback => 'About & Feedback';

  @override
  String get settingsStartupScreenTitle => 'Startup Screen';

  @override
  String get settingsStartupScreenLastRead => 'Last Read Book';

  @override
  String get settingsThemeTitle => 'Theme';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsThemeSystemDefault => 'System default';

  @override
  String get settingsColorThemeTitle => 'Color Theme';

  @override
  String get settingsPureBlackTitle => 'Pure black dark theme';

  @override
  String get settingsPureBlackSubtitle =>
      'For AMOLED screens: black backgrounds in dark mode and on the reader\'s dark pages';

  @override
  String get settingsLibraryColumnsTitle => 'Library columns';

  @override
  String get settingsLibraryColumnsAuto => 'Auto';

  @override
  String get settingsColorThemeMekuruRed => 'Mekuru Red';

  @override
  String get settingsColorThemeIndigo => 'Indigo';

  @override
  String get settingsColorThemeTeal => 'Teal';

  @override
  String get settingsColorThemeDeepPurple => 'Deep Purple';

  @override
  String get settingsColorThemeBlue => 'Blue';

  @override
  String get settingsColorThemeGreen => 'Green';

  @override
  String get settingsColorThemeOrange => 'Orange';

  @override
  String get settingsColorThemePink => 'Pink';

  @override
  String get settingsColorThemeBlueGrey => 'Blue Grey';

  @override
  String get settingsFontSizeTitle => 'Font Size';

  @override
  String settingsPointsValue({required int points}) {
    return '$points pt';
  }

  @override
  String get settingsColorModeTitle => 'Color Mode';

  @override
  String get settingsColorModeNormal => 'Normal';

  @override
  String get settingsColorModeSepia => 'Sepia';

  @override
  String get settingsColorModeDark => 'Dark';

  @override
  String get settingsFontFamilyTitle => 'Font';

  @override
  String get settingsFontFamilyBook => 'Book default';

  @override
  String get settingsFontFamilyMincho => 'Mincho';

  @override
  String get settingsFontFamilyGothic => 'Gothic';

  @override
  String get settingsFontAdd => 'Add font…';

  @override
  String get settingsFontAddNotAFont => 'This file isn\'t a font.';

  @override
  String get settingsFontAddCollection =>
      'Font collections (.ttc) aren\'t supported. Pick a .ttf or .otf file.';

  @override
  String get settingsFontAddTooLarge =>
      'This font is too large (over 29.99 MB).';

  @override
  String get settingsFontAddFailed => 'Couldn\'t add this font.';

  @override
  String get settingsFontRemoveTooltip => 'Remove font';

  @override
  String get settingsFontRemoveTitle => 'Remove font?';

  @override
  String settingsFontRemoveBody({required String name}) {
    return '“$name” will be removed from Mekuru. The file you added it from is not affected.';
  }

  @override
  String get settingsSepiaIntensityTitle => 'Sepia Intensity';

  @override
  String get settingsKeepScreenOnTitle => 'Keep Screen On';

  @override
  String get settingsKeepScreenOnSubtitle =>
      'Prevent screen from sleeping while reading';

  @override
  String settingsHorizontalMarginValue({required int pixels}) {
    return 'Horizontal Margin: ${pixels}px';
  }

  @override
  String settingsVerticalMarginValue({required int pixels}) {
    return 'Vertical Margin: ${pixels}px';
  }

  @override
  String get settingsLineSpacingTitle => 'Line Spacing';

  @override
  String get settingsLetterSpacingTitle => 'Letter Spacing';

  @override
  String get settingsSpacingBook => 'Book';

  @override
  String settingsLineSpacingValue({required double value}) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String valueString = valueNumberFormat.format(value);

    return '$valueString';
  }

  @override
  String settingsLetterSpacingValue({required int percent}) {
    return '+$percent%';
  }

  @override
  String get settingsSwipeSensitivityTitle => 'Swipe Sensitivity';

  @override
  String settingsPercentValue({required int percent}) {
    return '$percent%';
  }

  @override
  String get settingsSwipeSensitivityHint =>
      'Lower = less finger movement needed to swipe';

  @override
  String get settingsManageDictionariesSubtitle =>
      'Import, reorder, enable/disable';

  @override
  String get settingsLookupFontSizeTitle => 'Lookup Font Size';

  @override
  String get settingsFilterRomanLetterEntriesTitle => 'Hide English Headwords';

  @override
  String get settingsFilterRomanLetterEntriesSubtitle =>
      'Search for \"dog\" and see 犬, not the English word \"dog\"';

  @override
  String get settingsAutoFocusSearchTitle => 'Auto-Focus Search';

  @override
  String get settingsAutoFocusSearchSubtitle =>
      'Open keyboard when dictionary tab is selected';

  @override
  String settingsAnkiDroidIntegrationTitle({required String app}) {
    return '$app Integration';
  }

  @override
  String get settingsAnkiDroidIntegrationSubtitle =>
      'Configure note type, deck, and field mapping';

  @override
  String get settingsProUnavailableSubtitle =>
      'Pro services are temporarily unavailable.';

  @override
  String get settingsProSubtitle =>
      'Unlock auto-crop, book highlights, and manga OCR';

  @override
  String get settingsWhiteThresholdTitle => 'White Threshold';

  @override
  String settingsWhiteThresholdSubtitle({required int threshold}) {
    return '$threshold (lower values ignore more near-white artifacts)';
  }

  @override
  String get settingsCustomOcrServerTitle => 'Custom OCR Server';

  @override
  String get settingsCustomOcrServerNotConfigured =>
      'Not configured. Add your own server URL and shared key.';

  @override
  String settingsCustomOcrServerConfigured({required String url}) {
    return '$url\nUse the same shared key configured on your server.';
  }

  @override
  String get settingsCustomOcrServerUrlLabel => 'Server URL';

  @override
  String get settingsCustomOcrServerUrlHint => 'http://192.168.1.100:8000';

  @override
  String get settingsCustomOcrServerLearnHow =>
      'Learn how to run your own server';

  @override
  String get settingsCustomOcrServerTestAction => 'Test connection';

  @override
  String get settingsCustomOcrServerTesting => 'Testing connection...';

  @override
  String settingsCustomOcrServerHealthy({required String status}) {
    return 'Connected. /health returned status: $status.';
  }

  @override
  String get settingsCustomOcrServerKeyLabel => 'Custom shared key';

  @override
  String get settingsCustomOcrServerKeyHint => 'Required AUTH_API_KEY';

  @override
  String get settingsCustomOcrServerDescription =>
      'Enter the same shared AUTH_API_KEY used by your OCR server. Mekuru sends it as Authorization: Bearer <key> for remote manga OCR requests.';

  @override
  String get settingsCustomOcrServerUrlRequired => 'Enter your server URL.';

  @override
  String get settingsCustomOcrServerUrlInvalid =>
      'Enter a full http:// or https:// server URL.';

  @override
  String get settingsCustomOcrServerUrlSpacesOrSymbols =>
      'Remove spaces and symbols like < > from the server address.';

  @override
  String get settingsCustomOcrServerAllowSelfSigned =>
      'Accept self-signed certificate';

  @override
  String get settingsCustomOcrServerAllowSelfSignedSubtitle =>
      'For an https:// server that uses its own certificate. Mekuru then accepts any certificate this server presents.';

  @override
  String get settingsCustomOcrServerKeyRequired =>
      'A shared key is required for custom servers.';

  @override
  String get settingsDownloadsSubtitle => 'Dictionaries, kanji data, and more';

  @override
  String get settingsBackupRestoreTitle => 'Backup & Restore';

  @override
  String get settingsBackupRestoreSubtitle => 'Back up and restore your data';

  @override
  String get settingsSendFeedbackSubtitle =>
      'Report a bug or suggest a feature';

  @override
  String get settingsFeedbackThanks => 'Thank you for your feedback!';

  @override
  String get settingsFeedbackFailed =>
      'Failed to send feedback. Please try again.';

  @override
  String get settingsRateMekuruTitle => 'Rate Mekuru';

  @override
  String get settingsRateMekuruSubtitle => 'Enjoying Mekuru? Leave a review';

  @override
  String get settingsDocumentationTitle => 'Documentation';

  @override
  String get settingsDocumentationSubtitle => 'Guides and how-to articles';

  @override
  String get settingsAboutMekuruTitle => 'About Mekuru';

  @override
  String get settingsAboutMekuruSubtitle => 'Version, licenses, and more';

  @override
  String get feedbackTitle => 'Send Feedback';

  @override
  String get feedbackNameLabel => 'Name';

  @override
  String get feedbackNameHint => 'Your name';

  @override
  String get feedbackEmailLabel => 'Email';

  @override
  String get feedbackEmailHint => 'your@email.com';

  @override
  String get feedbackMessageLabel => 'Message';

  @override
  String get feedbackRequired => '(required)';

  @override
  String get feedbackMessageHint => 'Describe your bug or feature request...';

  @override
  String get feedbackMessageRequiredError => 'Please enter a message';

  @override
  String get backupTitle => 'Backup & Restore';

  @override
  String get backupSectionBackup => 'Reading data backup';

  @override
  String get backupCreateNowTitle => 'Create reading data backup';

  @override
  String get backupCreateNowSubtitle =>
      'Saves your settings, reading progress, bookmarks, highlights, vocabulary and stats to a small .mekuru file. Books, manga and dictionaries are not included.';

  @override
  String get backupExportTitle => 'Export reading data backup (.mekuru)';

  @override
  String get backupExportSubtitle =>
      'Save the latest reading data backup to a file of your choice.';

  @override
  String get backupScopeNoteTitle => 'Two kinds of backup';

  @override
  String get backupScopeNoteBody =>
      'Reading data backup (.mekuru): a small file with your settings, dictionary order, bookmarks, highlights, vocabulary and reading stats. Importing it merges into what is already in Mekuru. Full backup (.zip): everything, including your books, manga and dictionaries. Restoring it replaces everything in Mekuru on this device.';

  @override
  String get backupScopeNoteRestore =>
      'After importing reading data, re-import the same EPUB or manga content and its history comes back. Reading-time history is only restored if this device has none yet; vocabulary stats are merged in. Matching dictionary settings can be applied later from Dictionary Manager.';

  @override
  String get backupAutoBackupIntervalTitle => 'Auto-backup interval';

  @override
  String get backupIntervalOff => 'Off';

  @override
  String get backupIntervalDaily => 'Daily';

  @override
  String get backupIntervalWeekly => 'Weekly';

  @override
  String get backupImportFileTitle => 'Import reading data (.mekuru)';

  @override
  String get backupImportFileSubtitle =>
      'Merges settings, progress, bookmarks, highlights and vocabulary from a .mekuru file into Mekuru. Re-import the same EPUB or manga content to bring back its history.';

  @override
  String get backupSectionHistory => 'Reading data backup history';

  @override
  String get backupNoBackupsYet => 'No reading data backups yet';

  @override
  String get backupCreatedSuccess => 'Reading data backup created';

  @override
  String get backupNoBackupsToExport =>
      'No reading data backups to export. Create one first.';

  @override
  String get backupExportedSuccess => 'Reading data backup exported';

  @override
  String get backupInvalidFile =>
      'Please select a .mekuru reading data backup file.';

  @override
  String backupBooksUpdatedFromBackup({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count books updated from backup',
      one: '$count book updated from backup',
    );
    return '$_temp0';
  }

  @override
  String get backupConflictDialogTitle => 'Conflicting Books';

  @override
  String get backupConflictDialogBody =>
      'The following books already have reading data. Select which to overwrite with backup data:';

  @override
  String backupConflictInBackup({required String progress}) {
    return 'In backup: $progress';
  }

  @override
  String backupConflictOnDevice({required String progress}) {
    return 'On this device: $progress';
  }

  @override
  String get backupConflictSkipAll => 'Skip All';

  @override
  String backupConflictOverwriteSelected({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Overwrite $count',
      one: 'Overwrite $count',
    );
    return '$_temp0';
  }

  @override
  String get backupBookTypeEpub => 'EPUB';

  @override
  String get backupBookTypeManga => 'Manga';

  @override
  String get backupRestoreSummarySettingsRestored => 'Settings restored';

  @override
  String get backupRestoreSummarySettingsPartial =>
      'Some settings could not be restored';

  @override
  String backupRestoreSummaryWords({required int added, required int skipped}) {
    return '$added words added, $skipped skipped';
  }

  @override
  String backupRestoreSummaryBooksRestored({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count books restored',
      one: '$count book restored',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreSummaryBooksPending({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count books are waiting for the same EPUB or manga content to be re-imported',
      one:
          '$count book is waiting for the same EPUB or manga content to be re-imported',
    );
    return '$_temp0';
  }

  @override
  String get backupRestoreComplete => 'Restore complete';

  @override
  String get backupRestoreDialogTitle => 'Import reading data?';

  @override
  String backupRestoreDialogBody({required String fileName}) {
    return 'This merges settings and reading data from $fileName into Mekuru: bookmarks, highlights, vocabulary lists and progress. It does not restore books, manga or dictionary files. After importing, re-import the same EPUB or manga content to bring back its history. Reading-time history is only restored if this device has none yet; vocabulary stats are merged in. Your current settings will be overwritten.';
  }

  @override
  String get backupQueueDictionaryPreferencesTitle =>
      'Queue dictionary settings from this backup';

  @override
  String get backupQueueDictionaryPreferencesBody =>
      'You can apply matching dictionary order and enabled states later from Dictionary Manager.';

  @override
  String backupRestoreSummaryDictionaryPreferencesQueued({
    required int matching,
    required int missing,
  }) {
    return 'Dictionary settings queued: $matching ready to apply, $missing missing and will be skipped';
  }

  @override
  String get backupRestoreSummaryDictionaryPreferencesSkipped =>
      'Dictionary settings were not queued';

  @override
  String get backupDeleteDialogTitle => 'Delete Backup?';

  @override
  String backupDeleteDialogBody({required String fileName}) {
    return 'Delete $fileName? This cannot be undone.';
  }

  @override
  String get backupHistoryTypeAuto => 'Auto backup';

  @override
  String get backupHistoryTypeManual => 'Manual backup';

  @override
  String get readerDismiss => 'Dismiss';

  @override
  String get readerLoadTimeout =>
      'Reader took too long to load. Tap retry to try again.';

  @override
  String get readerStorageFullPlaceNotSaved =>
      'This device is out of storage, so Mekuru can\'t save your place in this book until you free up some space.';

  @override
  String get readerUserFontFailed =>
      'Couldn\'t load this font; showing the book\'s own font.';

  @override
  String get readerVerticalTextNonNativeWarning =>
      'This book was not originally formatted for vertical text. Some display issues may occur.';

  @override
  String get readerHorizontalTextNonNativeWarning =>
      'This book was originally formatted for vertical text. Some display issues may occur in horizontal mode.';

  @override
  String get readerBookmarkRemoved => 'Bookmark removed';

  @override
  String get readerDictionaryLoading =>
      'Dictionary is still loading — try again in a moment.';

  @override
  String get readerDictionaryUnavailable =>
      'Dictionary failed to load. Restart the app to try again.';

  @override
  String get readerPageBookmarked => 'Page bookmarked';

  @override
  String get readerTableOfContents => 'Table of Contents';

  @override
  String get readerRemoveBookmarkTooltip => 'Remove Bookmark';

  @override
  String get readerBookmarkPageTooltip => 'Bookmark Page';

  @override
  String get readerViewBookmarksTooltip => 'View Bookmarks';

  @override
  String get readerHighlightsTooltip => 'Highlights';

  @override
  String get readerQuickSettings => 'Quick Settings';

  @override
  String get readerBrightnessFollowSystem => 'Follow system brightness';

  @override
  String get readerBrightnessTitle => 'Brightness';

  @override
  String get readerSettingsSectionDisplay => 'Display';

  @override
  String get readerSettingsSectionBehavior => 'Behavior';

  @override
  String get readerFuriganaTitle => 'Furigana';

  @override
  String get readerFuriganaOff => 'Off';

  @override
  String get readerFuriganaBook => 'Book';

  @override
  String get readerFuriganaAllKanji => 'All kanji';

  @override
  String get readerFuriganaAboveLevel => 'JLPT';

  @override
  String get readerFuriganaJlptLevelTitle => 'Furigana for kanji above';

  @override
  String get readerSmallKanaFuriganaTitle => 'Small kana in furigana';

  @override
  String get readerSmallKanaFuriganaSubtitle => 'Show いっしょ, not いつしよ';

  @override
  String get readerSmallKanaFuriganaInfo =>
      'Some older books print furigana in full-size kana, so 一緒 reads いつしよ. With this on, Mekuru shows いっしょ when its own reading of the word agrees. The book file isn\'t changed.';

  @override
  String get readerAllSettingsTooltip => 'All settings';

  @override
  String get mangaSettingsSectionReading => 'Reading';

  @override
  String get mangaSettingsSectionImage => 'Image';

  @override
  String get mangaSettingsSectionLookup => 'Lookup';

  @override
  String get mangaViewModeTitle => 'View Mode';

  @override
  String get readerAnimationsTitle => 'Animations';

  @override
  String get readerAnimationsSubtitle => 'Turn off for e-reader displays';

  @override
  String get settingsReadingTitle => 'Reader Settings';

  @override
  String get settingsSectionReading => 'Reading';

  @override
  String get settingsReadingSubtitle =>
      'Text size, colors, margins, and manga defaults';

  @override
  String get settingsReadingSectionShared => 'All books';

  @override
  String get settingsReadingSectionEpub => 'EPUB';

  @override
  String get settingsReadingSectionManga => 'Manga';

  @override
  String get settingsReadingEpubSubtitle => 'Text, page, furigana and controls';

  @override
  String get settingsReadingMangaSubtitle =>
      'View mode, background and page turns';

  @override
  String get settingsReadingLookupTitle => 'Dictionary Popup';

  @override
  String get settingsReadingLookupSubtitle => 'Text size and transparency';

  @override
  String get settingsReadingBothTitle => 'Both Readers';

  @override
  String get settingsReadingBothSubtitle =>
      'Screen, animations and volume buttons';

  @override
  String get settingsReadingBothSubtitleIos => 'Screen and animations';

  @override
  String get settingsReadingHeaderText => 'Text';

  @override
  String get settingsReadingHeaderPage => 'Page';

  @override
  String get settingsReadingHeaderControls => 'Controls';

  @override
  String get settingsReadingHeaderDefaults => 'Defaults';

  @override
  String get settingsReadingMangaDefaultsHint =>
      'A manga keeps its own choice once you pick one while reading it.';

  @override
  String get readerVerticalTextTitle => 'Vertical Text';

  @override
  String get readerSplitVerticalTextTitle => 'Split Vertical Text';

  @override
  String get readerSplitVerticalTextSubtitle =>
      'Show two stacked text blocks per page';

  @override
  String get readerTwoPageTitle => 'Two pages on wide screens';

  @override
  String get readerScrollViewTitle => 'Scroll View';

  @override
  String get readerScrollViewSubtitle =>
      'Slide through each chapter instead of turning pages';

  @override
  String get readerThisBook => 'This book';

  @override
  String get readerReadingDirectionTitle => 'Reading Direction';

  @override
  String get readerReadingDirectionRtl => 'Right to Left';

  @override
  String get readerReadingDirectionLtr => 'Left to Right';

  @override
  String get readerDisableLinksTitle => 'Disable Links';

  @override
  String get readerDisableLinksSubtitle =>
      'Tap linked text to look up words instead of navigating';

  @override
  String get readerHighlightSelectionTooltip => 'Highlight selection';

  @override
  String get commonCopy => 'Copy';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonNotSelected => 'Not selected';

  @override
  String get commonUnknown => 'Unknown';

  @override
  String get commonRename => 'Rename';

  @override
  String get commonTitleLabel => 'Title';

  @override
  String get libraryBookmarksTitle => 'Bookmarks';

  @override
  String get libraryChangeCoverAction => 'Change Cover';

  @override
  String get libraryExportFuriganaTitle => 'Export as EPUB';

  @override
  String get libraryExportFuriganaDialogTitle => 'Furigana in exported book';

  @override
  String get libraryExportFuriganaMatchBook => 'As published';

  @override
  String get libraryExportFuriganaAboveLevel => 'Kanji above JLPT level';

  @override
  String get libraryExportFuriganaNone => 'None (remove existing)';

  @override
  String get libraryExportFuriganaAction => 'Export';

  @override
  String get libraryExportFuriganaProgress => 'Preparing EPUB…';

  @override
  String get libraryExportFuriganaDone => 'EPUB exported';

  @override
  String get libraryExportFuriganaUnavailable =>
      'Furigana engine is unavailable — try again in a moment';

  @override
  String get libraryConvertToMangaTitle => 'Convert to manga';

  @override
  String get libraryConvertToMangaSubtitle =>
      'For manga EPUBs where every page is an image';

  @override
  String get libraryConvertToMangaConfirmTitle => 'Convert to manga?';

  @override
  String get libraryConvertToMangaConfirmBody =>
      'The book opens in the manga reader afterwards, but tap lookup won\'t work until its pages have OCR — run OCR from the book menu with Mekuru Pro\'s self-hosted server, or export the book as CBZ and process it with mokuro. The EPUB copy stored in the app is removed and the reading position is reset. To undo, re-import the original file.';

  @override
  String get libraryConvertToMangaAction => 'Convert';

  @override
  String get libraryConvertToMangaProgress => 'Converting…';

  @override
  String get libraryConvertToMangaDone => 'Converted to manga';

  @override
  String get libraryConvertToMangaNotEligible =>
      'This EPUB doesn\'t look like a manga — its pages aren\'t single images';

  @override
  String get libraryExportCbzTitle => 'Export as CBZ';

  @override
  String get libraryExportCbzSubtitle =>
      'Share the page images as a comic archive';

  @override
  String get libraryExportCbzProgress => 'Preparing CBZ…';

  @override
  String get libraryExportCbzDone => 'CBZ exported';

  @override
  String get libraryExportCbzEmpty => 'No pages to export';

  @override
  String get libraryExportCbzSafUnsupported =>
      'This book\'s images are stored outside the app, so it can\'t be exported';

  @override
  String get libraryFolderEmpty =>
      'No books here yet. Long-press a book in your library and choose \"Add to collection\".';

  @override
  String get librarySelectTooltip => 'Select';

  @override
  String librarySelectedCount({required int count}) {
    return '$count selected';
  }

  @override
  String get librarySelectAllTooltip => 'Select all';

  @override
  String get libraryDeselectAllTooltip => 'Deselect all';

  @override
  String get libraryRemoveFromFolderAction => 'Remove from this folder';

  @override
  String get commonAdd => 'Add';

  @override
  String get libraryAddToCollectionAction => 'Add to collection';

  @override
  String get libraryAddToFavorites => 'Add to favorites';

  @override
  String get libraryRemoveFromFavorites => 'Remove from favorites';

  @override
  String get libraryFavoriteBadge => 'Favorite';

  @override
  String get libraryNewCollectionAction => 'New collection';

  @override
  String get libraryCollectionNameLabel => 'Name';

  @override
  String get libraryRenameCollectionTitle => 'Rename collection';

  @override
  String get libraryDeleteCollectionConfirmTitle => 'Delete collection?';

  @override
  String libraryDeleteCollectionConfirmBody({required String name}) {
    return '\"$name\" will be deleted. Books stay in your library.';
  }

  @override
  String libraryRemoveFromFolderConfirmTitle({required int count}) {
    return 'Remove $count books from this folder?';
  }

  @override
  String get libraryRemoveFromFolderConfirmBody =>
      'The books stay in your library.';

  @override
  String get commonRemove => 'Remove';

  @override
  String get libraryRenameBookTitle => 'Rename Book';

  @override
  String get libraryDeleteBookTitle => 'Delete Book';

  @override
  String libraryDeleteBookBody({required String title}) {
    return 'Delete \"$title\" from your library?';
  }

  @override
  String get dictionaryManagerTitle => 'Dictionary Manager';

  @override
  String get dictionaryManagerImportTooltip => 'Import Dictionary';

  @override
  String get dictionaryManagerEmptySubtitle =>
      'Tap + to import a Yomitan dictionary (.zip)\nor collection (.json)';

  @override
  String get dictionaryManagerBrowseDownloads => 'Browse Downloads';

  @override
  String get dictionaryManagerBrowseDownloadsCaption =>
      'Download dictionaries and other assets';

  @override
  String dictionaryManagerImportedOn({required String date}) {
    return 'Imported $date';
  }

  @override
  String get dictionaryManagerSupportedFormatsTitle => 'Supported Formats';

  @override
  String get dictionaryManagerSupportedFormatsYomitan =>
      'Yomitan dictionary (.zip)\nAny dictionary that can be imported into Yomitan is supported. These are .zip files containing term bank JSON files.';

  @override
  String get dictionaryManagerSupportedFormatsCollection =>
      'Yomitan collection (.json)\nA Dexie database export containing multiple dictionaries in a single file. You can export this from Yomitan\'s settings under Backup.';

  @override
  String get dictionaryManagerOrderTitle => 'Dictionary Order';

  @override
  String get dictionaryManagerOrderBody =>
      'Drag dictionaries using the handle on the left to reorder them. The order here controls the order that definitions appear when you tap a word while reading.';

  @override
  String get dictionaryManagerPendingBackupTitle =>
      'Backup dictionary settings ready';

  @override
  String get dictionaryManagerPendingBackupBody =>
      'Apply the dictionary order and enabled states saved in your restored backup. Missing dictionaries will be skipped.';

  @override
  String dictionaryManagerPendingBackupMatching({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matching dictionaries installed',
      one: '1 matching dictionary installed',
      zero: '0 matching dictionaries installed',
    );
    return '$_temp0';
  }

  @override
  String dictionaryManagerPendingBackupMissing({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dictionaries missing and will be skipped',
      one: '1 dictionary missing and will be skipped',
      zero: '0 dictionaries missing',
    );
    return '$_temp0';
  }

  @override
  String get dictionaryManagerPendingBackupNoMatches =>
      'Install at least one matching dictionary to apply these backup settings.';

  @override
  String get dictionaryManagerPendingBackupApplyButton =>
      'Apply Backup Settings';

  @override
  String get dictionaryManagerPendingBackupWarningTitle =>
      'Overwrite current dictionary settings?';

  @override
  String get dictionaryManagerPendingBackupWarningBody =>
      'This will overwrite the current order and enabled or disabled state for matching dictionaries. Missing dictionaries will be skipped.';

  @override
  String dictionaryManagerPendingBackupApplied({
    required int applied,
    required int missing,
  }) {
    return 'Applied backup settings to $applied dictionaries. Skipped $missing missing dictionaries.';
  }

  @override
  String get dictionaryManagerEnablingTitle => 'Enabling & Disabling';

  @override
  String get dictionaryManagerEnablingBody =>
      'Use the toggle switch to enable or disable a dictionary. Disabled dictionaries are not searched when looking up words.';

  @override
  String get dictionaryManagerFindingTitle => 'Finding Dictionaries';

  @override
  String get dictionaryManagerFindingPrefix =>
      'Browse compatible dictionaries at ';

  @override
  String get dictionaryManagerDeleteTitle => 'Delete Dictionary';

  @override
  String dictionaryManagerDeleteBody({required String name}) {
    return 'Delete \"$name\" and all its entries?\nThis cannot be undone.';
  }

  @override
  String get ankidroidDataSourceExpression => 'Expression';

  @override
  String get ankidroidDataSourceReading => 'Reading';

  @override
  String get ankidroidDataSourceFurigana => 'Furigana (Anki format)';

  @override
  String get ankidroidDataSourceGlossary => 'Glossary / Meaning';

  @override
  String get ankidroidDataSourceSentenceContext => 'Sentence Context';

  @override
  String get ankidroidDataSourceFrequency => 'Frequency Rank';

  @override
  String get ankidroidDataSourceDictionaryName => 'Dictionary Name';

  @override
  String get ankidroidDataSourcePitchAccent => 'Pitch Accent';

  @override
  String get ankidroidDataSourceEmpty => '(Empty)';

  @override
  String get ankidroidPermissionNotGrantedLong =>
      'AnkiDroid permission not granted. Make sure AnkiDroid is installed and try again.';

  @override
  String get ankidroidCouldNotConnectLong =>
      'Could not connect to AnkiDroid. Make sure AnkiDroid is installed and running.';

  @override
  String get ankidroidPermissionNotGrantedShort =>
      'AnkiDroid permission not granted.';

  @override
  String ankidroidCouldNotConnectShort({required String app}) {
    return 'Could not connect to $app.';
  }

  @override
  String ankidroidFailedToAddNote({required String app}) {
    return 'Failed to add note. Make sure $app is running and the selected note type and deck still exist.';
  }

  @override
  String get ankidroidSettingsNoteTypeSection => 'Note Type';

  @override
  String get ankidroidSettingsNoteTypeTitle => 'Anki Note Type';

  @override
  String get ankidroidSettingsDefaultDeckSection => 'Default Deck';

  @override
  String get ankidroidSettingsTargetDeckTitle => 'Target Deck';

  @override
  String get ankidroidSettingsFieldMappingSection => 'Field Mapping';

  @override
  String get ankidroidSettingsFieldMappingHelp =>
      'These are the fields of your Anki note type. Tap one to choose what Mekuru fills it with.';

  @override
  String get ankidroidSettingsDefaultTagsSection => 'Default Tags';

  @override
  String get ankidroidSettingsDefaultTagsHelp =>
      'Comma-separated tags applied to every exported note.';

  @override
  String get ankidroidTagsHint => 'mekuru, japanese';

  @override
  String get ankidroidSettingsSelectNoteType => 'Select Note Type';

  @override
  String get ankidroidSettingsSelectDeck => 'Select Deck';

  @override
  String ankidroidSettingsMapFieldTo({required String ankiFieldName}) {
    return 'Map \"$ankiFieldName\" to:';
  }

  @override
  String ankidroidSettingsMapPreviewLookedUp({required String word}) {
    return 'Previews use \"$word\", the word you looked up.';
  }

  @override
  String ankidroidSettingsMapPreviewExample({required String word}) {
    return 'Previews use the example word \"$word\".';
  }

  @override
  String ankidroidCardSettingsTooltip({required String app}) {
    return 'Mekuru\'s $app Settings';
  }

  @override
  String get ankidroidCardDeckTitle => 'Deck';

  @override
  String get ankidroidCardTagsTitle => 'Tags';

  @override
  String get ankidroidCardAddToAnki => 'Add to Anki';

  @override
  String ankidroidNoteTypeMissing({required String app}) {
    return 'The configured note type no longer exists in Anki. Choose a new one in Mekuru\'s $app settings.';
  }

  @override
  String ankidroidStaleMappingBanner({required String fields}) {
    return 'Some mapped fields no longer exist in Anki: $fields. Tap to fix the field mapping.';
  }

  @override
  String ankidroidMissingInAnki({required String name}) {
    return '$name — no longer exists in Anki';
  }

  @override
  String ankidroidStaleFieldSubtitle({required String source}) {
    return 'No longer exists in Anki — mapped to $source';
  }

  @override
  String ankidroidReassignFieldTo({required String source}) {
    return 'Move \"$source\" to:';
  }

  @override
  String get mangaReaderSettingsTitle => 'Reader Settings';

  @override
  String get mangaViewModeSingle => 'Single';

  @override
  String get mangaViewModeSpread => 'Spread';

  @override
  String get mangaViewModeScroll => 'Scroll';

  @override
  String get mangaAutoCropSubtitle => 'Remove empty margins';

  @override
  String get mangaAutoCropInfo =>
      'Trims the white margins around each page so the art fills more of the screen. Your image files aren\'t changed.\n\nIf it cuts too much or too little, adjust White Threshold in Settings › Reader Settings › Manga, then tap Re-run Auto-Crop.';

  @override
  String get mangaAutoCropRerunTitle => 'Re-run Auto-Crop';

  @override
  String get mangaAutoCropRerunSubtitle =>
      'Re-scan every page image for this book';

  @override
  String get mangaTransparentLookupTitle => 'Transparent Lookup';

  @override
  String get mangaTransparentLookupSubtitle => 'See-through dictionary sheet';

  @override
  String get mangaPageTurnEdgeZoneTitle => 'Page Turn Edge Zone';

  @override
  String get mangaPageTurnEdgeZoneSubtitle =>
      'How much of each device edge is reserved for page turns.';

  @override
  String get mangaDebugWordOverlayTitle => 'Debug Word Overlay';

  @override
  String get mangaDebugWordOverlaySubtitle => 'Show word bounding boxes';

  @override
  String get mangaAutoCropComputeTitle => 'Compute Auto-Crop?';

  @override
  String get mangaAutoCropComputeBody =>
      'Auto-crop needs to scan every page image for this book before it can be enabled. This may take a minute.';

  @override
  String get mangaAutoCropRerunDialogTitle => 'Re-run Auto-Crop?';

  @override
  String get mangaAutoCropRerunDialogBody =>
      'Auto-crop will re-scan every page image for this book and replace the saved crop bounds. This may take a minute.';

  @override
  String get mangaAutoCropComputingProgress =>
      'Computing auto-crop bounds. This may take a minute.';

  @override
  String get mangaAutoCropRecomputingProgress =>
      'Recomputing auto-crop bounds. This may take a minute.';

  @override
  String get mangaAutoCropBoundsRefreshed => 'Auto-crop bounds refreshed.';

  @override
  String get mangaAutoCropSetupFailed =>
      'Couldn\'t set up auto-crop. Try again.';

  @override
  String get ocrRunActionTitle => 'Run OCR';

  @override
  String get ocrRemoveActionTitle => 'Delete OCR';

  @override
  String get ocrRemoveBody =>
      'Delete all OCR text and word overlays from this manga? You can run OCR again later.';

  @override
  String get ocrRemoveSubtitle => 'Delete all OCR text from this book';

  @override
  String get ocrRemovedFromBook => 'OCR deleted from this book';

  @override
  String get ocrRestoreOriginalMokuroBody =>
      'Delete the current OCR and restore the original OCR imported from the Mokuro/HTML file?';

  @override
  String get ocrRestoreOriginalMokuroSubtitle =>
      'Delete the current OCR and restore the original Mokuro/HTML OCR';

  @override
  String get ocrRemovePdfSubtitle =>
      'Delete the OCR text added to this PDF; its own text stays';

  @override
  String get ocrRemovePdfBody =>
      'Delete the OCR text added to this PDF? Text that came with the PDF stays.';

  @override
  String get ocrOriginalMokuroRestored => 'Original Mokuro/HTML OCR restored';

  @override
  String get readerEditNoteTitle => 'Edit Note';

  @override
  String get readerAddNoteHint => 'Add a note...';

  @override
  String get readerCopiedToClipboard => 'Copied to clipboard';

  @override
  String get aboutPrivacyPolicyTitle => 'Privacy Policy';

  @override
  String get aboutPrivacyPolicySubtitle =>
      'See how Mekuru handles local and OCR data';

  @override
  String get aboutOpenSourceLicensesTitle => 'Open Source Licenses';

  @override
  String get aboutOpenSourceLicensesSubtitle =>
      'View licenses for dependencies';

  @override
  String get aboutTagline => '\"to turn pages\"';

  @override
  String get aboutEpubJsLicenseTitle => 'epub.js License';

  @override
  String get downloadsKanjidicTitle => 'KANJIDIC';

  @override
  String get readerBookmarksTitle => 'Bookmarks';

  @override
  String get readerNoBookmarksYet =>
      'No bookmarks yet.\nTap the bookmark icon while reading to add one.';

  @override
  String get readerNoHighlightsYet =>
      'No highlights yet.\nSelect text while reading to add one.';

  @override
  String readerBookmarkProgressDate({
    required String progress,
    required String date,
  }) {
    return '$progress - $date';
  }

  @override
  String aboutVersion({required String version}) {
    return 'Version $version';
  }

  @override
  String get aboutDescription =>
      'A Japanese-first EPUB reader with vertical text, offline dictionary, and vocabulary management.';

  @override
  String get attributionsTitle => 'Attributions';

  @override
  String get aboutAttributionsTitle => 'Attributions';

  @override
  String get aboutAttributionsSubtitle => 'Data sources, licenses, and credits';

  @override
  String get attributionUniDicTitle => 'UniDic';

  @override
  String get attributionUniDicDescription =>
      'Enhanced furigana morphological analysis is powered by UniDic, a corpus dictionary maintained by the National Institute for Japanese Language and Linguistics (NINJAL).';

  @override
  String get attributionUniDicLicense =>
      'Distributed under the BSD/GPL/LGPL triple license.';

  @override
  String get aboutKanjiVgTitle => 'KanjiVG';

  @override
  String get aboutKanjiVgDescription =>
      'Kanji stroke order data is provided by the KanjiVG project, created by Ulrich Apel.';

  @override
  String get aboutLicensedUnderPrefix => 'Licensed under the ';

  @override
  String get aboutLicenseSuffix => ' license.';

  @override
  String get aboutProjectLabel => 'Project: ';

  @override
  String get aboutSourceLabel => 'Source: ';

  @override
  String get aboutJpdbTitle => 'JPDB Frequency Dictionary';

  @override
  String get aboutJpdbDescription =>
      'Word frequency data is provided by the JPDB frequency dictionary, distributed via yomitan-dictionaries by Kuuuube.';

  @override
  String get aboutDataSourceLabel => 'Data source: ';

  @override
  String get aboutDictionaryLabel => 'Dictionary: ';

  @override
  String get aboutJmdictKanjidicTitle => 'JMdict, JMnedict & KANJIDIC';

  @override
  String get aboutJmdictKanjidicDescriptionPrefix =>
      'Japanese-multilingual dictionary data is provided by the JMdict/EDICT project and kanji dictionary data by the KANJIDIC project, both created by Jim Breen and the ';

  @override
  String get aboutJmdictLabel => 'JMdict: ';

  @override
  String get aboutKanjidicLabel => 'KANJIDIC: ';

  @override
  String get aboutEpubJsTitle => 'epub.js';

  @override
  String get aboutEpubJsDescription =>
      'EPUB rendering is powered by epub.js, an open source JavaScript EPUB reader library.';

  @override
  String get dictionaryPartOfSpeechNoun => 'Noun';

  @override
  String get dictionaryPartOfSpeechPronoun => 'Pronoun';

  @override
  String get dictionaryPartOfSpeechPrefix => 'Prefix';

  @override
  String get dictionaryPartOfSpeechSuffix => 'Suffix';

  @override
  String get dictionaryPartOfSpeechCounter => 'Counter';

  @override
  String get dictionaryPartOfSpeechNumeric => 'Numeric';

  @override
  String get dictionaryPartOfSpeechExpression => 'Expression';

  @override
  String get dictionaryPartOfSpeechInterjection => 'Interjection';

  @override
  String get dictionaryPartOfSpeechConjunction => 'Conjunction';

  @override
  String get dictionaryPartOfSpeechParticle => 'Particle';

  @override
  String get dictionaryPartOfSpeechCopula => 'Copula';

  @override
  String get dictionaryPartOfSpeechAuxiliary => 'Auxiliary';

  @override
  String get dictionaryPartOfSpeechAuxiliaryVerb => 'Auxiliary verb';

  @override
  String get dictionaryPartOfSpeechAuxiliaryAdjective => 'Auxiliary adjective';

  @override
  String get dictionaryPartOfSpeechIAdjective => 'I-adjective';

  @override
  String get dictionaryPartOfSpeechNaAdjective => 'Na-adjective';

  @override
  String get dictionaryPartOfSpeechNoAdjective => 'No-adjective';

  @override
  String get dictionaryPartOfSpeechPreNounAdjectival => 'Pre-noun adjectival';

  @override
  String get dictionaryPartOfSpeechAdverb => 'Adverb';

  @override
  String get dictionaryPartOfSpeechToAdverb => 'To-adverb';

  @override
  String get dictionaryPartOfSpeechAdverbialNoun => 'Adverbial noun';

  @override
  String get dictionaryPartOfSpeechSuruVerb => 'Suru verb';

  @override
  String get dictionaryPartOfSpeechKuruVerb => 'Kuru verb';

  @override
  String get dictionaryPartOfSpeechIchidanVerb => 'Ichidan verb';

  @override
  String get dictionaryPartOfSpeechGodanVerb => 'Godan verb';

  @override
  String get dictionaryPartOfSpeechZuruVerb => 'Zuru verb';

  @override
  String get dictionaryPartOfSpeechIntransitiveVerb => 'Intransitive verb';

  @override
  String get dictionaryPartOfSpeechTransitiveVerb => 'Transitive verb';

  @override
  String get statsHeroReadingTime => 'Reading time';

  @override
  String get statsHeroCharactersRead => 'Characters read';

  @override
  String get statsHeroWordsAdded => 'Words added';

  @override
  String get statsFormatAll => 'All';

  @override
  String get statsFormatEpub => 'EPUB';

  @override
  String get statsFormatManga => 'Manga';

  @override
  String get statsPeriodWeek => 'Week';

  @override
  String get statsPeriodMonth => 'Month';

  @override
  String get statsPeriodYear => 'Year';

  @override
  String get statsPeriodAll => 'All';

  @override
  String get statsUnavailable => 'Reading stats aren\'t available right now.';

  @override
  String get statsHeatmapTitle => 'Reading activity';

  @override
  String get statsHeatmapLegendLess => 'Less';

  @override
  String get statsHeatmapLegendMore => 'More';

  @override
  String get statsHeatmapLookups => 'Lookups';

  @override
  String get statsBestDayMarker => 'Best day';

  @override
  String statsVolumePageCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '$count page',
    );
    return '$_temp0';
  }

  @override
  String get statsLookupRateTitle => 'Lookup rate';

  @override
  String get statsLookupRateSubtitle => 'Lookups per 1,000 characters';

  @override
  String get statsVocabGrowthTitle => 'Vocabulary growth';

  @override
  String statsVocabWordCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '$count word',
    );
    return '$_temp0';
  }

  @override
  String statsDurationHoursMinutes({required int hours, required int minutes}) {
    return '${hours}h ${minutes}m';
  }

  @override
  String statsDurationMinutes({required int minutes}) {
    return '${minutes}m';
  }

  @override
  String get mangaReaderFailedToLoad => 'Failed to load manga';

  @override
  String get mangaReaderNoPages => 'No pages found';

  @override
  String get serverSettingsSyncNow => 'Sync now';

  @override
  String serverSettingsConnectionSubtitle({
    required String serverType,
    required String baseUrl,
  }) {
    return '$serverType · $baseUrl';
  }

  @override
  String get serverSettingsDisabled => 'disabled';

  @override
  String get serverSettingsLinkExisting => 'Link existing books';

  @override
  String get serverSettingsEdit => 'Edit';

  @override
  String get serverSettingsEmptyHint =>
      'Connect a self-hosted Komga or Kavita server to browse and download its books, and keep reading progress in sync.';

  @override
  String get serverSettingsAddServer => 'Add server';

  @override
  String get serverSettingsMatching => 'Matching your library…';

  @override
  String get serverSettingsNoMatches =>
      'No new matches found — books can also be linked from the server browser';

  @override
  String serverSettingsLinkedCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Linked $count books and synced their progress',
      one: 'Linked 1 book and synced its progress',
    );
    return '$_temp0';
  }

  @override
  String serverSettingsLinkFailed({required String reason}) {
    return 'Linking failed: $reason';
  }

  @override
  String get serverSettingsSyncing => 'Syncing…';

  @override
  String serverSettingsSyncedWithFailures({
    required int pushed,
    required int failed,
  }) {
    return 'Synced $pushed books, $failed failed';
  }

  @override
  String serverSettingsSynced({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Synced $count books',
      one: 'Synced 1 book',
    );
    return '$_temp0';
  }

  @override
  String get serverSettingsAlreadyInSync => 'Everything already in sync';

  @override
  String get serverDialogEditTitle => 'Edit server';

  @override
  String get serverDialogNameLabel => 'Name';

  @override
  String get serverDialogNameHint => 'My server';

  @override
  String get serverDialogUrlLabel => 'Server URL';

  @override
  String get serverDialogUrlHint => 'https://server:port';

  @override
  String get serverDialogSecretLabel => 'API key';

  @override
  String get serverDialogSecretLabelKomga => 'API key (or user:password)';

  @override
  String get serverDialogSecretKeepHint => 'Leave blank to keep current';

  @override
  String get serverDialogEnabled => 'Enabled';

  @override
  String get serverDialogAllowSelfSigned => 'Accept self-signed certificate';

  @override
  String get serverDialogAllowSelfSignedSubtitle =>
      'For an https:// server that uses its own certificate. Mekuru then accepts any certificate this server presents.';

  @override
  String get serverDialogConnectionOk => 'Connection OK';

  @override
  String serverDialogConnectionFailed({required String reason}) {
    return 'Failed: $reason';
  }

  @override
  String get serverDialogTest => 'Test';

  @override
  String get serverDialogRemoveTitle => 'Remove server?';

  @override
  String get serverDialogRemoveBody =>
      'Downloaded books and reading progress stay on this device — only the server link is removed.';

  @override
  String get serverBrowseNoLibraries => 'No libraries on this server';

  @override
  String get serverBrowseSearchHint => 'Search this server';

  @override
  String get serverBrowseNoSeries => 'No series found';

  @override
  String serverBrowseBookCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count books',
      one: '$count book',
    );
    return '$_temp0';
  }

  @override
  String get serverBrowseAlreadyInLibraryTitle =>
      'This book is already on your device';

  @override
  String serverBrowseAlreadyInLibraryBody({required String title}) {
    return 'Link \"$title\" to sync its reading progress with the server, or download a separate copy.';
  }

  @override
  String get serverBrowseDownloadAnyway => 'Download anyway';

  @override
  String get serverBrowseLinkExistingCopy => 'Link existing copy';

  @override
  String serverBrowseLinked({required String title}) {
    return 'Linked \"$title\"';
  }

  @override
  String serverBrowseAddedToLibrary({required String title}) {
    return '\"$title\" added to library!';
  }

  @override
  String serverBrowseDownloadFailed({required String reason}) {
    return 'Download failed: $reason';
  }

  @override
  String get serverBrowseDownloadStopped => 'Download stopped';

  @override
  String get serverCertificateUntrusted =>
      'The server\'s certificate isn\'t trusted. If it uses its own (self-signed) certificate, turn on \"Accept self-signed certificate\".';

  @override
  String get serverErrorSignInRejected =>
      'The server rejected the API key or password.';

  @override
  String get serverErrorUnreachable =>
      'Couldn\'t reach the server. Check the URL and your connection.';

  @override
  String serverErrorStatus({required int status}) {
    return 'The server returned error $status.';
  }

  @override
  String backgroundWorkDownloading({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Downloading $count books',
      one: 'Downloading 1 book',
    );
    return '$_temp0';
  }

  @override
  String backgroundWorkScanning({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Recognizing text in $count books',
      one: 'Recognizing text in 1 book',
    );
    return '$_temp0';
  }

  @override
  String backgroundWorkPercent({required int percent}) {
    return '$percent% done';
  }

  @override
  String get serverBrowseBookGone => 'Book is no longer on this device';

  @override
  String serverLinkDropped({required String title}) {
    return '\"$title\" is no longer on the server, so it stopped syncing. Link it again from the server\'s book list.';
  }

  @override
  String get serverBrowseNoBooks => 'No books in this series';

  @override
  String serverBrowsePageCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '$count page',
    );
    return '$_temp0';
  }

  @override
  String get backupReadingDataBadge => '.mekuru';

  @override
  String get backupFullBadge => '.zip';

  @override
  String get backupWrongKindFullBackup =>
      'This is a .zip file, not a reading data backup. If it is a Mekuru full backup, use Restore full backup instead.';

  @override
  String get backupWrongKindReadingData =>
      'This is a reading data backup (.mekuru), not a full backup. Use Import reading data instead.';

  @override
  String get backupFullSectionTitle => 'Full backup';

  @override
  String get backupFullScopeBody =>
      'Everything in one large .zip file: books, manga, dictionaries, fonts, settings and reading data. Restoring it replaces everything in Mekuru on this device; other apps and files are untouched. Manual only.';

  @override
  String get backupFullNotIncluded =>
      'Not included: the downloaded KanjiVG stroke order data, OCR models and translation models (download them again from Settings) and the reading data backup history.';

  @override
  String get backupFullNotIncludedIos =>
      'Not included: the downloaded KanjiVG stroke order data and OCR models (download them again from Settings) and the reading data backup history.';

  @override
  String get backupFullExportTitle => 'Export full backup (.zip)…';

  @override
  String get backupFullExportSubtitle =>
      'Choose a folder. The file can be several gigabytes; the backup keeps running in the background and shows its progress in a notification.';

  @override
  String get backupFullRestoreTitle => 'Restore full backup (.zip)…';

  @override
  String get backupFullRestoreSubtitle =>
      'Replaces everything in Mekuru on this device with the contents of a full backup. Runs in the background; Mekuru closes once the files are copied.';

  @override
  String get backupFullReplacesChip => 'Replaces Mekuru\'s data';

  @override
  String get backupFullProgressPreparing => 'Preparing…';

  @override
  String backupFullProgressBytes({
    required String done,
    required String total,
  }) {
    return '$done of $total';
  }

  @override
  String backupFullExported({required String size}) {
    return 'Full backup saved ($size)';
  }

  @override
  String backupFullExportedWithSkipped({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Full backup saved; $count files could not be read and were skipped',
      one: 'Full backup saved; $count file could not be read and was skipped',
    );
    return '$_temp0';
  }

  @override
  String get backupFullCancelled => 'Cancelled. Nothing was changed.';

  @override
  String get backupFullBusy =>
      'A book import is still running. Wait for it to finish, then try again.';

  @override
  String backupFullNotEnoughSpace({required String size}) {
    return 'Not enough free space on this device. About $size more is needed.';
  }

  @override
  String backupFullTooNew({required String version}) {
    return 'This full backup was made with Mekuru $version. Update Mekuru, then try again.';
  }

  @override
  String get backupFullInvalid => 'This file is not a Mekuru full backup.';

  @override
  String get backupFullPendingRestore =>
      'A previous full restore is still waiting to finish. Close Mekuru completely and reopen it first.';

  @override
  String get backupFullFailed => 'The full backup stopped before it finished.';

  @override
  String get backupFullRestoreFailed =>
      'The full restore stopped before it finished.';

  @override
  String get backupFullFailedFolder =>
      'Mekuru can no longer write to the folder you chose. Start the backup again and pick a folder.';

  @override
  String get backupFullFailedFileMoved =>
      'The unfinished backup file was moved or deleted. Start the backup again and leave the file where it is until it finishes.';

  @override
  String get backupFullFailedStorage =>
      'Mekuru couldn\'t read or write a file on this device. Make sure there is enough free space, then try again.';

  @override
  String get backupFullFailedSource =>
      'Mekuru can no longer open the backup file. Check that it is still where you picked it from, then start the restore again.';

  @override
  String get backupFullFailedStuck =>
      'It kept stopping without getting any further, so Mekuru ended it. Try again.';

  @override
  String get backupFullFailedStaging =>
      'Some of the files copied for the restore were missing. Restore the backup again.';

  @override
  String get backupFullReviewTitle => 'Review full backup';

  @override
  String get backupFullReviewInFile => 'In this file';

  @override
  String backupFullReviewCreated({
    required String date,
    required String version,
  }) {
    return 'Created $date with Mekuru $version';
  }

  @override
  String backupFullCountBooks({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count books',
      one: '$count book',
    );
    return '$_temp0';
  }

  @override
  String backupFullCountDictionaries({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dictionaries',
      one: '$count dictionary',
    );
    return '$_temp0';
  }

  @override
  String backupFullReviewExternalManga({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count manga were linked from folders outside Mekuru. Their pages are in this backup and will be stored inside Mekuru.',
      one:
          '$count manga was linked from a folder outside Mekuru. Its pages are in this backup and will be stored inside Mekuru.',
    );
    return '$_temp0';
  }

  @override
  String get backupFullReviewOnDevice => 'In Mekuru on this device now';

  @override
  String get backupFullReviewContinue => 'Continue';

  @override
  String get backupFullReplaceTitle => 'Delete Mekuru\'s data and replace it?';

  @override
  String backupFullReplaceBody({
    required String books,
    required String dictionaries,
  }) {
    return 'Everything currently in Mekuru on this device will be deleted: $books, $dictionaries, and all Mekuru settings and reading data. Nothing outside Mekuru is touched. This cannot be undone. Mekuru will close; reopen it to finish.';
  }

  @override
  String get backupFullReplaceAcknowledge =>
      'I understand that Mekuru\'s data on this device will be deleted';

  @override
  String get backupFullReplaceConfirm => 'Delete Mekuru data and replace';

  @override
  String get backupFullRestartTitle => 'Mekuru will close now';

  @override
  String get backupFullRestartBody =>
      'The full backup is ready. Mekuru closes to finish restoring; open it again to continue with your restored library.';

  @override
  String get backupFullRestartButton => 'Close Mekuru';

  @override
  String get backupFullExportSubtitleIos =>
      'The file can be several gigabytes. Keep Mekuru open while it is written; you choose where to save it at the end.';

  @override
  String get backupFullRestoreSubtitleIos =>
      'Replaces everything in Mekuru on this device with the contents of a full backup. Keep Mekuru open while the files are copied; it reloads at the end.';

  @override
  String backupFullReplaceBodyIos({
    required String books,
    required String dictionaries,
  }) {
    return 'Everything currently in Mekuru on this device will be deleted: $books, $dictionaries, and all Mekuru settings and reading data. Nothing outside Mekuru is touched. This cannot be undone. Mekuru reloads at the end to finish.';
  }

  @override
  String get backupFullReloadTitle => 'Mekuru will reload now';

  @override
  String get backupFullReloadBody =>
      'The full backup is ready. Mekuru reloads to finish restoring, then opens your restored library.';

  @override
  String get backupFullReloadButton => 'Reload Mekuru';

  @override
  String get backupFullRestoreComplete => 'Full restore complete';

  @override
  String backupFullRestoreBootFailed({required String reason}) {
    return '$reason Your previous data was kept.';
  }

  @override
  String get backupFullJobExportTitle => 'Backing up';

  @override
  String get backupFullJobRestoreTitle => 'Restoring';

  @override
  String get backupFullJobPhaseWriting => 'Writing backup…';

  @override
  String get backupFullJobPhaseChecking => 'Checking files already copied…';

  @override
  String get backupFullJobPhaseExtracting => 'Copying files…';

  @override
  String get backupFullJobPhaseFinishing => 'Finishing…';

  @override
  String get backupFullJobPhaseResuming => 'Resuming…';

  @override
  String backupFullJobPaused({required String reason}) {
    return '$reason Mekuru will try again when you reopen it.';
  }

  @override
  String get backupFullJobBackgroundHint =>
      'This keeps running if you leave Mekuru. Progress also shows in your notifications.';

  @override
  String get backupFullJobBackgroundHintIos =>
      'Keep Mekuru open on screen until this finishes. The screen stays on while it runs.';

  @override
  String get backupFullJobCancelConfirmExport =>
      'Stop the backup? What has been written so far will be deleted.';

  @override
  String get backupFullJobCancelConfirmRestore =>
      'Stop the restore? Nothing in Mekuru has changed yet; the copied files will be deleted.';

  @override
  String get backupFullJobKeepGoing => 'Keep going';

  @override
  String get backupFullJobStop => 'Stop';

  @override
  String get backupFullJobDone => 'Done';

  @override
  String get backupFullSaveButton => 'Save backup…';

  @override
  String get backupFullJobClose => 'Close';

  @override
  String get backupFullJobRenameFailed =>
      'The file was saved with a temporary name ending in .partial. Rename it to end in .zip before restoring from it.';

  @override
  String get backupFullIncomplete =>
      'This file is incomplete or damaged. Copy it again from where it was saved.';

  @override
  String get readerFuriganaWanikani => 'WaniKani';

  @override
  String get readerFuriganaWanikaniStageTitle => 'Hide furigana at';

  @override
  String get wanikaniStageApprentice => 'Apprentice and up';

  @override
  String get wanikaniStageGuru => 'Guru and up';

  @override
  String get wanikaniStageMaster => 'Master and up';

  @override
  String get wanikaniStageEnlightened => 'Enlightened and up';

  @override
  String get wanikaniStageBurned => 'Burned';

  @override
  String get readerFuriganaWanikaniLinkPrompt => 'Link your WaniKani account';

  @override
  String get settingsWanikaniSubtitle =>
      'Hide furigana for kanji you\'ve learned';

  @override
  String settingsWanikaniLinkedAs({required String username}) {
    return 'Linked as $username';
  }

  @override
  String get wanikaniSettingsIntro =>
      'Paste a WaniKani API token (a read-only token is enough). Mekuru downloads the SRS stage of every kanji and hides furigana for words made only of kanji you know.';

  @override
  String get wanikaniSettingsTokenLabel => 'API token';

  @override
  String get wanikaniSettingsGetToken => 'Get an API token';

  @override
  String get wanikaniSettingsLink => 'Link account';

  @override
  String get wanikaniSettingsUnlink => 'Unlink';

  @override
  String get wanikaniSettingsUnlinkConfirm =>
      'Unlink WaniKani? Mekuru forgets the token and the kanji list.';

  @override
  String get wanikaniSettingsSyncNow => 'Sync now';

  @override
  String wanikaniSettingsStatus({required int level, required int count}) {
    return 'Level $level · $count kanji synced';
  }

  @override
  String wanikaniSettingsLastSynced({required String time}) {
    return 'Last synced $time';
  }

  @override
  String get wanikaniSettingsRestoredNoToken =>
      'Kanji list restored from a backup. Link again to keep it updated.';

  @override
  String get wanikaniSettingsThresholdCaption =>
      'Pick WaniKani under Furigana in the reader settings to choose which kanji are hidden.';

  @override
  String wanikaniSettingsSyncDone({required int count}) {
    return 'Synced $count kanji';
  }

  @override
  String get wanikaniErrorTokenInvalid =>
      'WaniKani rejected this token. Create a new one and try again.';

  @override
  String get wanikaniErrorNetwork =>
      'Couldn\'t reach WaniKani. Check your connection.';

  @override
  String get wanikaniErrorRateLimited =>
      'WaniKani is rate limiting requests. Try again in a minute.';

  @override
  String get wanikaniErrorGeneric => 'WaniKani sync failed. Try again later.';

  @override
  String get libraryExportFuriganaWanikani => 'Kanji not yet known on WaniKani';

  @override
  String get readerFuriganaWanikaniStagePickerTitle =>
      'Hide furigana for kanji at';

  @override
  String get localOcrRecognize => 'Recognize text';

  @override
  String get localOcrRecognizeQuick =>
      'Recognize this page. Long press for more options';

  @override
  String localOcrQuickStartedOnDevice({
    required int count,
    required String pages,
  }) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Recognizing pages $pages on device',
      one: 'Recognizing page $pages on device',
    );
    return '$_temp0';
  }

  @override
  String localOcrQuickStartedRemote({
    required int count,
    required String pages,
  }) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Recognizing pages $pages on your OCR server',
      one: 'Recognizing page $pages on your OCR server',
    );
    return '$_temp0';
  }

  @override
  String get localOcrOptions => 'Options';

  @override
  String get localOcrAlreadyDone => 'This page already has OCR';

  @override
  String get localOcrOnDevice => 'On device';

  @override
  String get localOcrOnDeviceSubtitle => 'Offline after downloading the models';

  @override
  String get localOcrOnDeviceSubtitleIos =>
      'Offline, with Apple\'s text recognition. The scan keeps going after you leave Mekuru and pauses if iOS stops it.';

  @override
  String get localOcrRemote => 'Remote';

  @override
  String get localOcrRemoteSubtitle =>
      'Uses your OCR server and its existing access requirements';

  @override
  String get localOcrEntireManga => 'Entire manga';

  @override
  String localOcrThisPage({required int page}) {
    return 'Page $page';
  }

  @override
  String localOcrCoverage({required int done, required int total}) {
    return '$done of $total pages already have OCR';
  }

  @override
  String get localOcrMissingOnly => 'Only pages without OCR';

  @override
  String get localOcrReplace => 'Replace existing OCR';

  @override
  String get localOcrReplaceDescription =>
      'Existing results are kept until each replacement succeeds. Completed replacements are kept if you cancel.';

  @override
  String get localOcrChargingOnly => 'Only while charging';

  @override
  String localOcrStartPages({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Recognize $count pages',
      one: 'Recognize 1 page',
    );
    return '$_temp0';
  }

  @override
  String get localOcrNothingToDo =>
      'The selected pages already have OCR. Choose Replace existing OCR to scan them again.';

  @override
  String get localOcrModelTitle => 'Japanese manga OCR — manga-ocr';

  @override
  String get localOcrModelDescription =>
      'Recognize Japanese manga offline. Page images stay on your device. Using it needs Mekuru Pro, but anyone can download the models to test their device first.';

  @override
  String get localOcrModelDescriptionIos =>
      'Optional. Apple\'s text recognition finds and reads manga text without it; with it, manga-ocr reads the text more accurately. Page images stay on your device.';

  @override
  String localOcrDownloadSize({required String done, required String total}) {
    return '$done / $total downloaded';
  }

  @override
  String get localOcrDownloadRequired =>
      'Download the OCR models in Settings → Downloads, then return here to start.';

  @override
  String get localOcrModelsMissingBody =>
      'On-device OCR needs its models downloaded first. Open Downloads to get them, then come back and tap OCR again.';

  @override
  String get localOcrModelReady => 'Models installed · works offline';

  @override
  String get localOcrModelVerifying => 'Verifying model files…';

  @override
  String get localOcrUnsupported =>
      'On-device OCR requires a supported 64-bit ARM Android device. Remote OCR remains available.';

  @override
  String get localOcrPause => 'Pause';

  @override
  String get localOcrResume => 'Resume';

  @override
  String get localOcrCancelJob => 'Cancel scan';

  @override
  String get localOcrCancelDescription =>
      'Stop this scan and remove its remaining work? Completed OCR will be kept.';

  @override
  String get localOcrPaused => 'Paused';

  @override
  String get localOcrQueued => 'Queued';

  @override
  String get localOcrPreparing => 'Preparing models…';

  @override
  String get localOcrDetecting => 'Finding text…';

  @override
  String get localOcrRecognizing => 'Recognizing text…';

  @override
  String get localOcrPausing => 'Pausing…';

  @override
  String get localOcrCancelling => 'Cancelling…';

  @override
  String get localOcrCancelled => 'Scan cancelled · completed OCR kept';

  @override
  String get localOcrCompleted => 'OCR complete';

  @override
  String get localOcrCompletedErrors => 'Finished with page errors';

  @override
  String get localOcrFailed => 'OCR stopped after repeated page errors';

  @override
  String localOcrProgress({required int processed, required int total}) {
    return '$processed / $total pages processed';
  }

  @override
  String localOcrOutcomeCounts({
    required int succeeded,
    required int skipped,
    required int failed,
  }) {
    return '$succeeded saved · $skipped skipped · $failed failed';
  }

  @override
  String get localOcrRetryFailed => 'Retry failed pages';

  @override
  String get localOcrDismiss => 'Dismiss';

  @override
  String get localOcrInterrupted =>
      'The scan was interrupted. Resume to continue from saved progress.';

  @override
  String get localOcrLowMemory =>
      'Paused because the device is low on memory. Close other apps before resuming.';

  @override
  String get localOcrTooHot =>
      'Paused because the device is too hot. Let it cool before resuming.';

  @override
  String get localOcrLowBattery =>
      'Paused because the battery is below 15%. Charge the device before resuming.';

  @override
  String get localOcrChargingRequired =>
      'Connect a charger before resuming this scan.';

  @override
  String get localOcrBackgroundLimit =>
      'Android stopped background processing. Open Mekuru and resume the scan.';

  @override
  String get localOcrRuntimeError =>
      'The OCR runtime could not continue on this device. Progress is saved.';

  @override
  String get localOcrAccessLost =>
      'A manga image could not be read. Restore folder access before retrying.';

  @override
  String get localOcrStorageFull =>
      'There is not enough free storage to continue.';

  @override
  String get localOcrBusy =>
      'This manga already has an OCR job. Pause or cancel it before starting another.';

  @override
  String get localOcrModelBusy =>
      'Stop active OCR and downloads before changing the installed models.';

  @override
  String get localOcrLicenseTitle => 'Manga OCR models and runtime';

  @override
  String get localOcrLicenseRecognizer =>
      'manga-ocr by kha-white. Used for text recognition. Apache-2.0.';

  @override
  String get localOcrLicenseDetector =>
      'Comic Text Detector by dmMaze and contributors. Used for manga text detection. GPL-3.0 project; see artifact provenance and source notices.';

  @override
  String get localOcrLicenseRuntime =>
      'ONNX Runtime by Microsoft and contributors; OpenCV by the OpenCV contributors. Used for local inference and image processing.';

  @override
  String get localOcrLicenseOpen => 'View license and source notices';

  @override
  String get localOcrPageErrors => 'Page errors';

  @override
  String localOcrPageError({required int page, required String reason}) {
    return 'Page $page: $reason';
  }

  @override
  String get localOcrModelCorrupt =>
      'The model files failed verification. Remove and download the OCR models again.';

  @override
  String get localOcrMobileDownloadTitle => 'Download over mobile data?';

  @override
  String localOcrMobileDownloadBody({required String size}) {
    return 'The OCR model is $size. You\'re on mobile data or a hotspot, so downloading it may use your data plan. Any saved download progress will be reused.';
  }

  @override
  String get localOcrWifiLostIos =>
      'The download stopped because Wi-Fi disconnected. Finished files are kept. Tap Download to continue.';

  @override
  String get localOcrWaitingWifi =>
      'Waiting for Wi-Fi. Cancel and resume to use mobile data.';

  @override
  String get localOcrDownloadQueued => 'Waiting to download…';

  @override
  String get mobileDataVpnTitle => 'Download through your VPN?';

  @override
  String mobileDataVpnBody({required String size}) {
    return 'You\'re connected through a VPN, so Mekuru can\'t tell whether this download ($size) would use mobile data.';
  }

  @override
  String get localOcrEstimating => 'Estimating time remaining…';

  @override
  String localOcrReadingRegions({required int done, required int total}) {
    return '$done / $total text regions read';
  }

  @override
  String localOcrCurrentPage({required int page}) {
    return 'Recognizing page $page';
  }

  @override
  String get localOcrCopyDiagnostics => 'Copy OCR diagnostics';

  @override
  String get localOcrDiagnosticsCopied => 'OCR diagnostics copied';

  @override
  String get localOcrSpeedTest => 'Test device speed';

  @override
  String get localOcrSpeedTestRunning => 'Testing on-device OCR speed…';

  @override
  String localOcrSpeedTestResult({
    required String pageSeconds,
    required int minutes,
  }) {
    return 'About $pageSeconds s per page · a 200-page volume takes about $minutes min';
  }

  @override
  String get localOcrSpeedTestCancelled => 'Speed test cancelled';

  @override
  String get ankiConnectAddressLabel => 'AnkiConnect address';

  @override
  String get ankiConnectSetupHelp =>
      'In Anki on your computer, install the AnkiConnect add-on (code 2055492159), set \"webBindAddress\": \"0.0.0.0\" in its config and restart Anki. Keep this device and the computer on the same network, and allow local network access when asked. Then enter the computer\'s address, e.g. http://192.168.1.20:8765.';

  @override
  String get ankiConnectInvalidAddress =>
      'Enter an address like http://192.168.1.20:8765';

  @override
  String get ankiConnectConnect => 'Connect';

  @override
  String get ankiConnectCouldNotConnect =>
      'Could not connect to Anki. Check the address and make sure Anki is running on your computer.';

  @override
  String get ankiBackendLabel => 'Send cards to';

  @override
  String get ankiBackendAnkiMobile => 'AnkiMobile (this device)';

  @override
  String get ankiBackendAnkiConnect => 'Anki on a computer (AnkiConnect)';

  @override
  String get ankiMobileSetupHelp =>
      'AnkiMobile cannot tell other apps its note types, decks or fields, so type them here. The names must match AnkiMobile exactly.';

  @override
  String get ankiMobileNoteTypeLabel => 'Note type';

  @override
  String get ankiMobileDeckLabel => 'Deck';

  @override
  String get ankiMobileFieldNamesLabel => 'Field names, separated by commas';

  @override
  String get ankiMobileNamesRequired =>
      'Enter a note type, a deck and at least one field name.';

  @override
  String get ankiMobileCouldNotOpen =>
      'Could not open AnkiMobile. Make sure it is installed on this device.';

  @override
  String get catalogTitle => 'More Dictionaries';

  @override
  String get catalogEntrySubtitle =>
      'Names, Japanese–Japanese, other languages and more';

  @override
  String get catalogSectionJapaneseEnglish => 'Japanese–English';

  @override
  String get catalogSectionJapaneseJapanese => 'Japanese–Japanese';

  @override
  String get catalogSectionNames => 'Names';

  @override
  String get catalogSectionOtherLanguages => 'Other Languages';

  @override
  String get catalogJitendexDescription =>
      'Modern Japanese–English dictionary built on JMdict, with example sentences and a clearer layout.';

  @override
  String get catalogWiktionaryEnglishDescription =>
      'Japanese words from the English Wiktionary, with etymology, grammar notes and examples.';

  @override
  String get catalogWiktionaryJapaneseDescription =>
      'Japanese–Japanese dictionary from the Japanese Wiktionary. Definitions are in Japanese.';

  @override
  String get catalogWiktionaryChineseDescription =>
      'Japanese words from the Chinese Wiktionary, with definitions in Chinese.';

  @override
  String get catalogJmnedictDescription =>
      'Readings of Japanese names: people, places, companies and more.';

  @override
  String get catalogJmdictLanguageDescription =>
      'JMdict with definitions in this language.';

  @override
  String get catalogKanjidicLanguageDescription =>
      'Kanji meanings in this language, with on and kun readings.';

  @override
  String catalogSizes({required String download, required String installed}) {
    return '$download download · about $installed on device';
  }

  @override
  String catalogMobileDataBody({required String size}) {
    return 'This dictionary is about $size. You\'re on mobile data or a hotspot, so downloading it may use your data plan.';
  }

  @override
  String get dictionaryDownloadWifiLost =>
      'The download stopped because Wi-Fi disconnected. Tap Download to try again.';

  @override
  String get downloadWifiLostShort =>
      'The download stopped because Wi-Fi disconnected.';

  @override
  String get downloadStoppedInBackground =>
      'The download stopped because Mekuru was in the background. Tap Download to resume.';

  @override
  String get catalogFindMoreTitle => 'Find More Dictionaries';

  @override
  String get catalogFindMoreBody =>
      'These sites list many more Yomitan dictionaries, including ones Mekuru can\'t download for you. Download a dictionary\'s .zip file, then import it in the Dictionary Manager with the + button.';

  @override
  String get dictionaryManagerMoreDictionariesTooltip => 'More dictionaries';

  @override
  String get aboutCatalogDictionariesTitle => 'Jitendex & Wiktionary';

  @override
  String get aboutCatalogDictionariesDescription =>
      'Jitendex, by Stephen Kraus, is built on JMdict and on example sentences from the Tatoeba project (CC BY 2.0 FR). The Wiktionary dictionaries are built from Wiktionary by the wiktextract, Kaikki.org and Wiktionary to Yomitan projects.';

  @override
  String get aboutJmnedictLabel => 'JMnedict: ';

  @override
  String dictionaryManagerImportedOnVersion({
    required String date,
    required String version,
  }) {
    return 'Imported $date · version $version';
  }

  @override
  String get dictionaryImportParsingCollection => 'Parsing collection…';

  @override
  String dictionaryImportImportingCollection({
    required String name,
    required int current,
    required int total,
  }) {
    return 'Importing $name… ($current/$total dictionaries)';
  }

  @override
  String dictionaryImportImportingEntries({
    required int processed,
    required int total,
  }) {
    return 'Importing… $processed/$total';
  }

  @override
  String get dictionaryImportFinishing =>
      'Finishing up… this may take a minute';

  @override
  String dictionaryImportEntriesProgress({
    required int processed,
    required int total,
  }) {
    return '$processed/$total entries';
  }

  @override
  String dictionaryImportedEntries({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Imported $count entries successfully!',
      one: 'Imported 1 entry successfully!',
    );
    return '$_temp0';
  }

  @override
  String dictionaryImportedCollection({
    required int dictionaries,
    required int entries,
  }) {
    String _temp0 = intl.Intl.pluralLogic(
      dictionaries,
      locale: localeName,
      other: 'Imported $dictionaries dictionaries ($entries entries)',
      one: 'Imported 1 dictionary ($entries entries)',
    );
    return '$_temp0';
  }

  @override
  String get dictionaryImportNoneInCollection =>
      'No dictionaries found in collection';

  @override
  String backgroundWorkDictionaries({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Downloading $count dictionaries',
      one: 'Downloading 1 dictionary',
    );
    return '$_temp0';
  }

  @override
  String get catalogJmdictInstalledTitle => 'You already have JMdict';

  @override
  String get catalogJmdictInstalledBody =>
      'Jitendex is built on JMdict, so with both installed you\'ll see most definitions twice. Jitendex has a clearer layout and example sentences.\n\nReplace JMdict deletes JMdict once Jitendex has finished installing. You can download JMdict again anytime from More Dictionaries.';

  @override
  String get catalogReplaceJmdict => 'Replace JMdict';

  @override
  String youFreeBooksSubtitle({required int classics, required int readers}) {
    final intl.NumberFormat classicsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String classicsString = classicsNumberFormat.format(classics);

    return '$classicsString+ classics and $readers graded readers';
  }

  @override
  String youStatsSubtitle({required String duration}) {
    return '$duration this week';
  }

  @override
  String get youSettingsSubtitle => 'Reader, dictionaries, backup and more';

  @override
  String get statsScreenTitle => 'Reading stats';

  @override
  String get libraryFreeBooksTipInApp =>
      'Tip: Get free Japanese books, from graded readers to classics, right here in the app.';

  @override
  String get freeBooksTitle => 'Free books';

  @override
  String get freeBooksSearchHint => 'Search titles or authors';

  @override
  String get freeBooksNoResults => 'No books match. Try clearing some filters.';

  @override
  String get freeBooksCatalogFailed => 'Couldn\'t load the book list.';

  @override
  String get freeBooksSortPopular => 'Most popular';

  @override
  String get freeBooksSortEasiest => 'Easiest first';

  @override
  String get freeBooksSortHardest => 'Hardest first';

  @override
  String get freeBooksSortShortest => 'Shortest first';

  @override
  String get freeBooksSortLongest => 'Longest first';

  @override
  String get freeBooksSortByTitle => 'Title (kana order)';

  @override
  String get freeBooksSortByAuthor => 'Author (kana order)';

  @override
  String get freeBooksLevel => 'Level';

  @override
  String freeBooksLevelEstimate({required int level}) {
    return '~N$level';
  }

  @override
  String get freeBooksLevelBeyondN1 => 'Beyond N1';

  @override
  String get freeBooksLevelEstimateNote =>
      'Levels are estimates based on each book\'s kanji and sentence length, not official JLPT ratings.';

  @override
  String get freeBooksEstimatedLevel => 'Estimated level';

  @override
  String get freeBooksLength => 'Length';

  @override
  String get freeBooksLengthNote =>
      'Reading times use a typical learner\'s speed.';

  @override
  String get freeBooksLengthUnder10Minutes => 'Under 10 min';

  @override
  String get freeBooksLengthUnder30Minutes => '10–30 min';

  @override
  String get freeBooksLengthUnder1Hour => '30–60 min';

  @override
  String get freeBooksLengthUnder3Hours => '1–3 hours';

  @override
  String get freeBooksLengthLonger => 'Over 3 hours';

  @override
  String freeBooksLengthAtLearnerPace({
    required String time,
    required int characters,
  }) {
    final intl.NumberFormat charactersNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String charactersString = charactersNumberFormat.format(characters);

    return 'About $time at a typical learner\'s pace · $charactersString characters';
  }

  @override
  String get freeBooksGenre => 'Genre';

  @override
  String get freeBooksGenreFiction => 'Fiction';

  @override
  String get freeBooksGenreChildren => 'Children\'s stories';

  @override
  String get freeBooksGenrePoetry => 'Poetry';

  @override
  String get freeBooksGenrePlays => 'Plays';

  @override
  String get freeBooksGenreEssays => 'Essays';

  @override
  String get freeBooksGenreDiaries => 'Diaries and travel';

  @override
  String get freeBooksGenreHistory => 'History and biography';

  @override
  String get freeBooksGenrePhilosophy => 'Philosophy and religion';

  @override
  String get freeBooksGenreNonfiction => 'Other nonfiction';

  @override
  String get freeBooksGenreOther => 'Other';

  @override
  String get freeBooksSpelling => 'Spelling';

  @override
  String get freeBooksSpellingNote =>
      'Pre-war spelling uses old kana or old kanji forms, which is much harder for learners.';

  @override
  String get freeBooksSpellingModern => 'Modern';

  @override
  String get freeBooksSpellingOldKana => 'Pre-war kana';

  @override
  String get freeBooksSpellingOldKanji => 'Pre-war kanji and kana';

  @override
  String get freeBooksSpellingOther => 'Other';

  @override
  String get freeBooksHideInLibrary => 'Hide books in my library';

  @override
  String freeBooksResultCount({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString books',
      one: '$countString book',
    );
    return '$_temp0';
  }

  @override
  String get freeBooksClearFilters => 'Clear filters';

  @override
  String get freeBooksEasyPicks => 'Easy picks';

  @override
  String get freeBooksInLibrary => 'In your library';

  @override
  String get freeBooksViewOnAozora => 'View on Aozora Bunko';

  @override
  String get freeBooksDownloading => 'Downloading…';

  @override
  String get freeBooksRead => 'Read';

  @override
  String get freeBooksDownloadFailed =>
      'Couldn\'t download the book. The site may be busy or your connection dropped; try again.';

  @override
  String get freeBooksImportFailed =>
      'Mekuru couldn\'t add this book to your library.';

  @override
  String get freeBooksAozoraAttribution =>
      'From Aozora Bunko, a free library of Japanese books typed in by volunteers. Each book keeps their credits on its last page.';

  @override
  String get freeBooksTabGradedReaders => 'Graded readers';

  @override
  String get freeBooksTabAozora => 'Aozora Bunko';

  @override
  String get freeBooksTadokuSearchHint => 'Search graded readers';

  @override
  String get freeBooksTadokuLevelStart => 'Start';

  @override
  String get freeBooksTadokuPagesOnly => 'Pages only';

  @override
  String get freeBooksTadokuPagesOnlyNote =>
      'This book\'s PDF is pictures of pages, so its words can\'t be tapped. OCR (a Pro feature) can make them tappable.';

  @override
  String get freeBooksTadokuAudio => 'Its audio can be played on tadoku.org.';

  @override
  String get freeBooksViewOnTadoku => 'View on tadoku.org';

  @override
  String get freeBooksTadokuLicense => 'License: CC BY-NC-ND 4.0';

  @override
  String freeBooksTadokuLevel({required int level}) {
    return 'L$level';
  }

  @override
  String freeBooksTadokuLevelJlpt({required int level, required String jlpt}) {
    return 'L$level · $jlpt';
  }

  @override
  String freeBooksTadokuCharacters({required int characters}) {
    final intl.NumberFormat charactersNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String charactersString = charactersNumberFormat.format(characters);

    return '$charactersString characters';
  }

  @override
  String freeBooksTadokuAttribution({required String publisher}) {
    return 'Graded reader by NPO Tadoku Supporters ($publisher), free under CC BY-NC-ND 4.0. Mekuru downloads it from tadoku.org, unchanged.';
  }

  @override
  String get attributionFreeBooksTitle => 'Free books';

  @override
  String get attributionFreeBooksDescription =>
      'The classics come from Aozora Bunko, whose catalog is shared under CC BY 4.0. Their reading levels and lengths are estimated with the aozorabunko-clean dataset (CC BY 4.0). The graded readers are by NPO Tadoku Supporters, shared under CC BY-NC-ND 4.0 and downloaded unchanged from tadoku.org.';

  @override
  String readingProgressPercent({required int percent}) {
    return '$percent% read';
  }

  @override
  String get libraryBookOptions => 'Book options';

  @override
  String get highlightColorYellow => 'Yellow';

  @override
  String get readerSelectSentence => 'Select sentence';

  @override
  String readerPageOf({required int page, required int total}) {
    return 'Page $page of $total';
  }

  @override
  String get readerNextPage => 'Next page';

  @override
  String get readerPreviousPage => 'Previous page';

  @override
  String get readerShowHideControls => 'show or hide controls';

  @override
  String get readerSeekBarLabel => 'Reading position';

  @override
  String get readerVolumeKeysTitle => 'Volume buttons turn pages';

  @override
  String get readerVolumeKeysDownNext => 'Down: next';

  @override
  String get readerVolumeKeysUpNext => 'Up: next';

  @override
  String get ndlTextModelTitle => 'Scanned-book reader — NDLOCR-Lite';

  @override
  String get ndlTextModelDescription =>
      'On-device OCR uses it for books imported from PDFs, whose long lines of text it reads much more accurately. The scanned graded readers from Free books need it. Page images stay on your device.';

  @override
  String get ndlTextModelPromptTitle => 'Scanned-book reader needed';

  @override
  String ndlTextModelPromptBody({required String size}) {
    return 'This free book is scanned pages of text. On-device OCR reads them with the scanned-book reader, a $size download in Downloads.';
  }

  @override
  String get localOcrLicenseNdl =>
      'NDLOCR-Lite text recognition model © National Diet Library, Japan (国立国会図書館). Used without modification to read scanned books. CC BY 4.0.';

  @override
  String get lookupTabDictionary => 'Dictionary';

  @override
  String get lookupTabSentence => 'Sentence';

  @override
  String get sentenceTranslationTapToShow => 'Tap to show translation';

  @override
  String sentenceTranslationDownload({required String size}) {
    return 'Download Japanese translation ($size) to translate sentences offline.';
  }

  @override
  String get sentenceTranslationDownloadIos =>
      'Translating needs Apple\'s Japanese language pack.';

  @override
  String get sentenceTranslationUnsupported =>
      'Sentence translation isn\'t available on this device.';

  @override
  String get sentenceTranslationFailed => 'Couldn\'t translate this sentence.';

  @override
  String get sentenceTranslationEngine => 'Machine translation';

  @override
  String get sentenceTranslationEngineIos => 'Translated by Apple';

  @override
  String get sentenceTranslationEdit => 'Edit sentence';

  @override
  String get sentenceTranslateElsewhere => 'Translate in another app';

  @override
  String get sentenceTranslateElsewhereIos => 'Share';

  @override
  String get sentenceTranslateElsewhereChooser => 'Translate with';

  @override
  String get sentenceTranslateElsewhereNone =>
      'No app on this device can translate text';

  @override
  String get settingsSentenceTranslationTitle => 'Sentence translation';

  @override
  String get settingsSentenceTranslationShown => 'Show translation';

  @override
  String get settingsSentenceTranslationHidden => 'Hide until tapped';

  @override
  String get settingsSentenceTranslationOff => 'Off';

  @override
  String get downloadsSentenceTranslationTitle => 'Japanese translation';

  @override
  String get downloadsSentenceTranslationSubtitle =>
      'Translate the sentence around a looked-up word, offline.';

  @override
  String get ankidroidDataSourceSentenceTranslation => 'Sentence Translation';

  @override
  String get attributionFirefoxTranslationsTitle => 'Firefox Translations';

  @override
  String get attributionFirefoxTranslationsDescription =>
      'On Android, sentence translation runs Mozilla\'s Firefox Translations engine and models on your device.';

  @override
  String get sentenceTranslationLowMemoryTitle => 'This phone may struggle';

  @override
  String get sentenceTranslationLowMemoryBody =>
      'Sentence translation needs about 250 MB of memory. On this phone it may be slow or close Mekuru. If that happens, turn it off in Settings › Sentence translation.';

  @override
  String get sentenceTranslationTurnOff => 'Turn off';

  @override
  String get settingsTranslationModelTitle => 'Translation model';

  @override
  String get translationModelStandard => 'Standard';

  @override
  String get translationModelHigh => 'High quality';

  @override
  String translationModelStandardOption({required String size}) {
    return 'Standard ($size)';
  }

  @override
  String translationModelHighOption({required String size}) {
    return 'High quality ($size)';
  }

  @override
  String translationHighQualityDownloading({required String percent}) {
    return 'High quality: downloading $percent%';
  }

  @override
  String translationModelHighDownloadFirst({required String size}) {
    return 'Not downloaded yet. Tap to download ($size).';
  }

  @override
  String get translationHighQualityNotReady =>
      'High quality isn\'t ready yet; using Standard.';

  @override
  String get translationHighQualityCouldNotLoad =>
      'High quality couldn\'t load; using Standard.';

  @override
  String get translationHighQualityTooSlow =>
      'High quality is taking too long; using Standard for now.';

  @override
  String get translationHighQualityStarting =>
      'Starting High quality. The first translation can take a moment.';

  @override
  String get translationHighQualityDownloadFailedTitle =>
      'High quality download failed';

  @override
  String get translationHighQualityDownloadFailedBody =>
      'Try again from Downloads in Mekuru.';

  @override
  String get translationHighQualityNeedsStandard =>
      'High quality couldn\'t load. Download Standard to translate this sentence.';

  @override
  String get translationHighQualityLowMemoryBody =>
      'The high-quality model needs about 2 GB of memory. On this phone it may be slow or close Mekuru. If that happens, switch back in Settings › Translation model.';

  @override
  String get translationHighQualityUseStandard => 'Use Standard';

  @override
  String get downloadsHighQualityTitle => 'High-quality translation (Gemma 4)';

  @override
  String get downloadsHighQualitySubtitle =>
      'A larger model for better sentence translations, for phones with plenty of memory.';

  @override
  String get attributionGemmaTitle => 'Gemma 4';

  @override
  String get attributionGemmaDescription =>
      'On Android, the high-quality translation model is Google\'s Gemma 4, run on your device with LiteRT-LM.';

  @override
  String translationMobileDataBody({required String size}) {
    return 'The translation model is about $size. You\'re on mobile data or a hotspot, so downloading it may use your data plan.';
  }

  @override
  String get serverBrowseDownloadInterrupted =>
      'The download was interrupted. Download the book again.';

  @override
  String get serverErrorConnectionGone =>
      'The server connection was removed or turned off.';

  @override
  String get ocrErrorCertificateUntrusted =>
      'The OCR server\'s certificate isn\'t trusted. If it uses its own (self-signed) certificate, turn on \"Accept self-signed certificate\" in the Custom OCR Server settings.';

  @override
  String get ocrErrorAuthFailed =>
      'Authentication failed. Check the shared key in the Custom OCR Server settings.';

  @override
  String get ocrErrorJobForbidden =>
      'This OCR job belongs to a different account. Start a new OCR run.';

  @override
  String get ocrErrorNoCredits => 'Not enough OCR credits.';

  @override
  String get ocrErrorJobNotFound =>
      'The OCR job was not found. Start a new OCR run.';

  @override
  String get ocrErrorJobInactive =>
      'The OCR job is no longer active. Start a new OCR run.';

  @override
  String ocrErrorRejected({required String details}) {
    return 'The OCR server rejected the request: $details';
  }

  @override
  String ocrErrorServer({required int status}) {
    return 'OCR server error ($status). The server may be down or misconfigured.';
  }

  @override
  String get ocrErrorConnectFailed =>
      'Couldn\'t connect to the OCR server. Check the server URL and that the server is running.';

  @override
  String get ocrErrorTimedOut =>
      'The OCR server isn\'t responding (timed out).';

  @override
  String get ocrErrorHostNotFound =>
      'Couldn\'t find the OCR server\'s address. Check the server URL.';

  @override
  String ocrErrorStatus({required int status, required String details}) {
    return 'The OCR server returned error $status: $details';
  }

  @override
  String get ocrErrorMalformedResponse =>
      'The OCR server sent an answer Mekuru can\'t read. Make sure the server URL points to a compatible OCR server.';

  @override
  String get ocrErrorServerUrlInvalid =>
      'The OCR server URL is invalid. Use a full http:// or https:// URL.';

  @override
  String get ocrErrorSignInFailed => 'Couldn\'t sign in to the OCR service.';

  @override
  String ocrErrorPageImageMissing({required String path}) {
    return 'Couldn\'t read the manga image \"$path\". Check that the manga\'s image folder is still there.';
  }

  @override
  String ocrErrorPageImageAccessLost({required String path}) {
    return 'Couldn\'t read the manga image \"$path\" from the folder you chose. If the folder\'s access changed, import the manga again.';
  }

  @override
  String get ocrErrorRecognitionFailed => 'Text recognition failed.';

  @override
  String get localOcrImageUnsupported =>
      'The page image\'s format or size can\'t be read for OCR.';

  @override
  String get localOcrTooManyFailures =>
      'Several pages in a row failed, so the scan stopped. Progress is saved.';

  @override
  String get localOcrBookChanged =>
      'The manga changed or its files are missing. Start a new scan.';

  @override
  String get localOcrStillRunning =>
      'OCR is still running or stopping. Wait a moment and try again.';

  @override
  String get localOcrJobEnded => 'This scan has already stopped or finished.';

  @override
  String get localOcrDownloadNetwork =>
      'The download couldn\'t connect. Check your internet connection and try again.';

  @override
  String get localOcrDownloadDamaged =>
      'The downloaded file was damaged. Download it again.';

  @override
  String get localOcrModelInstallFailed =>
      'The downloaded models couldn\'t be installed. Try again.';

  @override
  String get proErrorLoadAccess =>
      'Couldn\'t check your Pro access. Try again later.';

  @override
  String get proErrorOffline =>
      'No internet connection. Check your connection and try again.';

  @override
  String get proErrorSignInRequired =>
      'Sign in with Google before using OCR billing features.';

  @override
  String get proErrorAppCheck =>
      'Mekuru couldn\'t verify itself with the server. Wait a few minutes and try again.';

  @override
  String proErrorStore({required String store}) {
    return 'Couldn\'t reach $store. Try again later.';
  }

  @override
  String get proErrorPurchasesUnavailable =>
      'Purchases aren\'t available on this device.';

  @override
  String get proErrorPurchaseNotStarted =>
      'The purchase didn\'t start. Try again.';

  @override
  String proErrorPurchaseTimeout({required String store}) {
    return '$store didn\'t finish the purchase in time. If you were charged, tap Restore Purchase.';
  }

  @override
  String get proPurchasePending =>
      'Your payment is being processed. Pro unlocks automatically once it\'s confirmed.';

  @override
  String get proErrorPaymentDeclined =>
      'Your payment couldn\'t be processed. Try a different payment method.';

  @override
  String get proErrorPurchaseCancelled => 'The purchase was cancelled.';

  @override
  String get proErrorPurchaseNotConfirmed =>
      'The purchase couldn\'t be confirmed. Tap Restore Purchase to try again.';

  @override
  String get proRestoreNothingFound =>
      'No Pro purchase was found for the Google account signed in to Google Play.';

  @override
  String get proRestoreNothingFoundIos =>
      'No Pro purchase was found for the Apple Account signed in to the App Store.';

  @override
  String get proErrorSignInCancelled => 'Google sign-in was cancelled.';

  @override
  String get proErrorTooManySignIns =>
      'Too many recent sign-in attempts. Wait a few minutes, then try again.';

  @override
  String settingsCustomOcrServerUnhealthy({required String status}) {
    return 'Connected, but /health reported status \"$status\" instead of \"ok\".';
  }

  @override
  String get downloadInterrupted =>
      'The download was interrupted. Tap Download to try again.';

  @override
  String get downloadsDownloadComplete => 'Download complete.';

  @override
  String get downloadsDeleted => 'Deleted.';

  @override
  String get downloadsDeleteFailed => 'Couldn\'t delete the files. Try again.';

  @override
  String get downloadsEnhancedFuriganaInstalledRestart =>
      'Enhanced dictionary installed. Restart the app to use it.';

  @override
  String get downloadsEnhancedFuriganaInstalledLowRam =>
      'Enhanced dictionary installed. Turn off Low RAM mode and restart the app to use it.';

  @override
  String get downloadsEnhancedFuriganaRemoved =>
      'Enhanced dictionary removed. Restart the app to switch back to the bundled dictionary.';

  @override
  String get downloadNotFinished => 'The download didn\'t finish. Try again.';

  @override
  String get commonNoSaveDialog =>
      'This device has no file picker, so Mekuru can\'t save files to storage here.';

  @override
  String get downloadWaitingConnection => 'Waiting for an internet connection.';

  @override
  String get downloadRetrying =>
      'The download was interrupted. Trying again shortly…';

  @override
  String get downloadsWordFrequencySwitchedOff =>
      'Installed, but turned off. Turn it on in Manage Dictionaries to rank search results.';

  @override
  String get localOcrCouldNotContinue => 'OCR couldn\'t continue. Try again.';

  @override
  String get serverErrorUnreadable =>
      'The server sent an answer Mekuru can\'t read. Make sure the URL points to your Komga or Kavita server.';

  @override
  String get serverErrorUnknown =>
      'The request couldn\'t be completed. Try again.';

  @override
  String get serverErrorSecureConnection =>
      'Couldn\'t make a secure connection to the server. If it doesn\'t use https, start its address with http://.';

  @override
  String get dictionaryImportUnreadable =>
      'This file couldn\'t be read as a dictionary. Import a Yomitan dictionary (.zip) or collection (.json).';

  @override
  String get dictionaryImportFailed =>
      'The dictionary couldn\'t be imported. Try again.';

  @override
  String get settingsLowRamModeTitle => 'Low RAM mode';

  @override
  String get settingsLowRamModeSubtitle =>
      'For e-ink readers and devices with 4 GB of RAM or less';

  @override
  String get lowRamModeHintTitle => 'Turn on Low RAM mode?';

  @override
  String get lowRamModeHintBody =>
      'This device has 4 GB of RAM or less. Low RAM mode makes Mekuru use less memory, so Android is less likely to close it when you switch apps. It turns off sentence translation, on-device OCR, the Enhanced Furigana Dictionary and animations. You can change this in Settings › Low RAM mode.';

  @override
  String get lowRamModeHintDontShowAgain => 'Don\'t show this again';

  @override
  String get lowRamModeTurnOn => 'Turn on';

  @override
  String get lowRamModeNotNow => 'Not now';

  @override
  String get lowRamModeCloseBody =>
      'The Enhanced Furigana Dictionary keeps about 250 MB of memory until Mekuru closes. Close Mekuru now to free it, then open it again.';

  @override
  String get lowRamModeCloseNow => 'Close Mekuru now';

  @override
  String get lowRamModeOffHere => 'Off in Low RAM mode';

  @override
  String get readerSearchTooltip => 'Search in book';

  @override
  String get readerSearchHint => 'Search this book';

  @override
  String get readerSearchNoResults => 'No matches in this book';

  @override
  String readerSearchResultCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matches',
      one: '1 match',
    );
    return '$_temp0';
  }

  @override
  String readerSearchResultsCapped({required int count}) {
    return 'Showing the first $count matches';
  }

  @override
  String get mangaDetectSpreadsTitle => 'Detect two-page spreads';

  @override
  String get mangaDetectSpreadsSubtitle =>
      'Show wide pages on their own in Spread view';

  @override
  String get mangaShiftSpreadsTitle => 'Shift pairs by one page';

  @override
  String get mangaShiftSpreadsSubtitle =>
      'For books whose pages pair up wrongly';

  @override
  String get mangaBackgroundTitle => 'Background';

  @override
  String get mangaBackgroundBlack => 'Black';

  @override
  String get mangaBackgroundGray => 'Gray';

  @override
  String get mangaBackgroundWhite => 'White';

  @override
  String get mangaBackgroundAuto => 'Auto';

  @override
  String get mangaBackgroundBlur => 'Blur';

  @override
  String get readerAddNote => 'Add note';

  @override
  String get libraryDeleteBookFailed =>
      'Couldn\'t delete the book. It\'s still in your library. Try again.';

  @override
  String get readerBookmarkDeleteFailed =>
      'Couldn\'t delete the bookmark. Try again.';

  @override
  String get readerHighlightDeleteFailed =>
      'Couldn\'t delete the highlight. Try again.';

  @override
  String get readerNoteSaveFailed => 'Couldn\'t save the note. Try again.';

  @override
  String get commonLoadFailed =>
      'Couldn\'t load this. Close Mekuru and open it again.';

  @override
  String get commonSearchFailed => 'The search didn\'t work. Try again.';

  @override
  String commonExportFailed({required String format}) {
    return 'Couldn\'t export the $format. Try again.';
  }

  @override
  String get ocrDeleteFailed => 'Couldn\'t delete the OCR text. Try again.';

  @override
  String get libraryConvertToMangaFailed =>
      'Couldn\'t convert the book. Try again.';

  @override
  String get libraryCoverChangeFailed =>
      'Couldn\'t change the cover. Try again.';

  @override
  String get libraryReadFolderFailed =>
      'Couldn\'t read the folder. Pick it again.';

  @override
  String get backupFullJobExportDoneTitle => 'Backup finished';

  @override
  String get backupFullNotSavedTitle => 'Backup not saved yet';

  @override
  String backupFullNotSaved({required String size}) {
    return 'The full backup ($size) is ready, but it is not saved yet. Choose where to keep it.';
  }

  @override
  String get backupFullDiscardButton => 'Close without saving';

  @override
  String get backupFullDiscardConfirm =>
      'Delete this backup? You have not saved it anywhere.';

  @override
  String get backupFullJobRestoreDoneTitle => 'Restore ready';

  @override
  String get backupNotCreated => 'Couldn\'t create the backup. Try again.';

  @override
  String get backupExportNotFinished =>
      'Couldn\'t export the backup. Try again.';

  @override
  String get backupFileNotOpened => 'Couldn\'t open the file. Try again.';

  @override
  String get backupRestoreNotFinished =>
      'Couldn\'t restore the backup. Try again.';

  @override
  String get backupTooNew =>
      'This backup was made with a newer Mekuru. Update Mekuru, then try again.';

  @override
  String get backupFileUnreadable =>
      'This backup file can\'t be read. Pick another one.';

  @override
  String get backupApplyNotFinished =>
      'Couldn\'t update the books from the backup. Try again.';

  @override
  String get backupFullNotStarted =>
      'Couldn\'t start the full backup. Try again.';

  @override
  String get backupFullRestoreNotStarted =>
      'Couldn\'t start the full restore. Try again.';

  @override
  String get dictionaryManagerPendingBackupFailed =>
      'Couldn\'t apply the backup settings. Try again.';

  @override
  String get libraryFavoriteChangeFailed =>
      'Couldn\'t change your favorites. Try again.';

  @override
  String get libraryRenameBookFailed => 'Couldn\'t rename the book. Try again.';

  @override
  String get libraryRenameCollectionFailed =>
      'Couldn\'t rename the collection. Try again.';

  @override
  String get libraryDeleteCollectionFailed =>
      'Couldn\'t delete the collection. Try again.';

  @override
  String get libraryCreateCollectionFailed =>
      'Couldn\'t create the collection. Try again.';

  @override
  String get libraryCollectionChangeFailed =>
      'Couldn\'t save the change to your collections. Try again.';

  @override
  String get mangaPageImageLoadFailed => 'Couldn\'t load this page\'s image.';

  @override
  String get mangaReaderPagesMissing =>
      'This manga\'s page data is missing. Import the manga again.';

  @override
  String get readerStoppedWhileOpening =>
      'The reader stopped while opening the book. Tap Retry to try again.';

  @override
  String get readerBookFileUnreadable =>
      'This book\'s file is missing or can\'t be read. Import the book again.';

  @override
  String get readerCouldNotOpen =>
      'The book couldn\'t be opened. Tap Retry to try again.';

  @override
  String get userDictionaryName => 'My definitions';

  @override
  String get userDictionarySubtitle => 'Definitions you added';

  @override
  String get userDictionaryDeleteBody =>
      'Delete My definitions?\nEvery definition you wrote yourself will be lost. This cannot be undone.';

  @override
  String get userDefinitionAdd => 'Add my definition';

  @override
  String get userDefinitionEdit => 'Edit my definition';

  @override
  String get userDefinitionTermLabel => 'Word';

  @override
  String get userDefinitionReadingLabel => 'Reading (optional)';

  @override
  String get userDefinitionDefinitionLabel => 'Definition';

  @override
  String userDefinitionDeleteTitle({required String term}) {
    return 'Delete your definition of “$term”?';
  }

  @override
  String get wordAudioPlayTooltip => 'Play word audio';

  @override
  String get wordAudioFailed => 'Couldn\'t play this word\'s audio.';

  @override
  String wordAudioMobileBody({required String size}) {
    return 'Word audio needs a word list of $size. You\'re on mobile data or a hotspot, so downloading it may use your data plan.';
  }

  @override
  String get wordAudioTitle => 'Word audio';

  @override
  String get wordAudioDescription =>
      'An AI voice reads dictionary words aloud. This word list is needed once; each word\'s sound then downloads when you tap its speaker. Pitch accents are Tokyo dialect and may be off on rarer words.';

  @override
  String get wordAudioReady =>
      'Word list installed. Tap the speaker in a lookup.';

  @override
  String get aboutWordAudioTitle => 'Word audio';

  @override
  String get aboutWordAudioDescription =>
      'Word audio is generated by AI with Google Cloud Text-to-Speech. It is not a recording of a person. Pitch accents are Tokyo dialect and may be off on rarer words.';

  @override
  String get aboutWordAudioVoiceLabel => 'Voice: ';

  @override
  String get aboutWordAudioAccentsLabel => 'Pitch accents: ';

  @override
  String get aboutWordAudioOtherAccentsLabel => 'Accents for other words: ';

  @override
  String get aboutWordAudioWordsLabel => 'Word list: ';

  @override
  String get ankidroidDataSourceWordAudio => 'Word Audio';

  @override
  String get ankidroidWordAudioPreview => 'Audio for this word';

  @override
  String ankidroidPitchGraphPreview({required String readings}) {
    return 'Pitch graph for $readings';
  }

  @override
  String get wordAudioAnkiFailed =>
      'The card was sent without audio, because the word\'s audio couldn\'t be added.';

  @override
  String get wordAudioPackTitle => 'Word audio offline pack';

  @override
  String get wordAudioPackDescription =>
      'Every word\'s audio on this device, so the speaker and Anki cards work without a connection.';

  @override
  String get wordAudioPackReady => 'Installed. Word audio works offline.';

  @override
  String wordAudioPackWarning({required String size}) {
    return 'This download is $size and stays on your device. Word audio works without it: each word then downloads when you tap its speaker.';
  }

  @override
  String wordAudioPackMobileBody({required String size}) {
    return 'The offline pack is $size. You\'re on mobile data or a hotspot, so downloading it may use your data plan.';
  }

  @override
  String get wordAudioPackFailedTitle => 'Word audio download failed';

  @override
  String get backgroundWorkWordAudio => 'Downloading word audio';

  @override
  String get dictionarySearchByRadical => 'Search by radical';

  @override
  String get radicalPickerHint => 'Tap the parts you can see in the kanji';

  @override
  String radicalPickerMatches({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString matching kanji',
      one: '$countString matching kanji',
    );
    return '$_temp0';
  }

  @override
  String get aboutRadkfileLabel => 'Search by radical (RADKFILE/KRADFILE): ';

  @override
  String get dictionarySearchByHandwriting => 'Draw a kanji';

  @override
  String get handwritingHint => 'Write one kanji, in stroke order if you can';

  @override
  String get handwritingUndoStroke => 'Undo stroke';

  @override
  String handwritingMobileDataBody({required String size}) {
    return 'The handwriting model is about $size. You\'re on mobile data or a hotspot, so downloading it may use your data plan.';
  }

  @override
  String get downloadsHandwritingTitle => 'Handwriting Recognition';

  @override
  String downloadsHandwritingDescription({required String size}) {
    return 'Draw kanji to look them up. Google\'s ML Kit model, about $size';
  }

  @override
  String get downloadsHandwritingDownloaded =>
      'Draw kanji in dictionary search and lookups';

  @override
  String get downloadsDeleteHandwritingTooltip => 'Delete handwriting model';

  @override
  String get downloadsDeleteHandwritingTitle => 'Delete Handwriting Model';

  @override
  String get downloadsDeleteHandwritingBody =>
      'Delete the handwriting recognition model? You can download it again later.';

  @override
  String get downloadsHandwritingAttributionPrefix =>
      'Handwriting recognition by ';
}
