import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/core/platform/capabilities.dart';
import 'package:mekuru/features/ankidroid/presentation/providers/ankidroid_providers.dart';
import 'package:mekuru/features/ankidroid/presentation/screens/ankidroid_settings_screen.dart';
import 'package:mekuru/features/backup/presentation/screens/backup_settings_screen.dart';
import 'package:mekuru/features/dictionary/data/models/dictionary_catalog.dart';
import 'package:mekuru/features/dictionary/presentation/screens/dictionary_catalog_screen.dart';
import 'package:mekuru/features/dictionary/presentation/screens/dictionary_manager_screen.dart';
import 'package:mekuru/features/manga/presentation/providers/local_ocr_providers.dart';
import 'package:mekuru/features/manga/presentation/providers/pro_access_provider.dart';
import 'package:mekuru/features/reader/data/models/reader_settings.dart';
import 'package:mekuru/features/reader/data/services/gemma_translation.dart';
import 'package:mekuru/features/reader/presentation/providers/reader_providers.dart';
import 'package:mekuru/features/reader/presentation/widgets/reader_settings/reader_setting_segments.dart';
import 'package:mekuru/features/settings/data/models/home_tab_layout.dart';
import 'package:mekuru/features/settings/data/models/setting_id.dart';
import 'package:mekuru/features/settings/data/services/app_settings_storage.dart';
import 'package:mekuru/features/settings/presentation/providers/app_settings_providers.dart';
import 'package:mekuru/features/settings/presentation/screens/about_screen.dart';
import 'package:mekuru/features/settings/presentation/screens/both_readers_settings_screen.dart';
import 'package:mekuru/features/settings/presentation/screens/downloads_screen.dart';
import 'package:mekuru/features/settings/presentation/screens/epub_settings_screen.dart';
import 'package:mekuru/features/settings/presentation/screens/lookup_settings_screen.dart';
import 'package:mekuru/features/settings/presentation/screens/manga_settings_screen.dart';
import 'package:mekuru/features/settings/presentation/screens/navigation_bar_settings_screen.dart';
import 'package:mekuru/features/settings/presentation/screens/reading_settings_screen.dart';
import 'package:mekuru/features/settings/presentation/widgets/home_tab_ui.dart';
import 'package:mekuru/features/settings/presentation/widgets/sentence_translation_rows.dart';
import 'package:mekuru/features/settings/presentation/widgets/setting_anchor.dart';
import 'package:mekuru/features/sync/presentation/screens/server_settings_screen.dart';
import 'package:mekuru/features/wanikani/presentation/screens/wanikani_settings_screen.dart';
import 'package:mekuru/l10n/generated/app_localizations.dart';
import 'package:mekuru/shared/theme/app_theme.dart';
import 'package:mekuru/shared/utils/app_routes.dart';

extension SettingsPageUi on SettingsPage {
  /// The page, with the row of [highlight] scrolled to and tinted.
  Route<void> route({SettingId? highlight}) {
    final (name, page) = switch (this) {
      SettingsPage.readerSettings => (
        'reading_settings',
        const ReadingSettingsScreen(),
      ),
      SettingsPage.epub => ('epub_settings', const EpubSettingsScreen()),
      SettingsPage.manga => ('manga_settings', const MangaSettingsScreen()),
      SettingsPage.dictionaryPopup => (
        'lookup_settings',
        const LookupSettingsScreen(),
      ),
      SettingsPage.bothReaders => (
        'both_readers_settings',
        const BothReadersSettingsScreen(),
      ),
      SettingsPage.dictionaries => (
        'dictionary_manager',
        const DictionaryManagerScreen(),
      ),
      SettingsPage.downloads => ('downloads', const DownloadsScreen()),
      SettingsPage.moreDictionaries => (
        'dictionary_catalog',
        const DictionaryCatalogScreen(),
      ),
      SettingsPage.anki => ('anki_settings', const AnkidroidSettingsScreen()),
      SettingsPage.wanikani => (
        'wanikani_settings',
        const WanikaniSettingsScreen(),
      ),
      SettingsPage.bookServers => (
        'server_settings',
        const ServerSettingsScreen(),
      ),
      SettingsPage.navigationBar => (
        'navigation_bar',
        const NavigationBarSettingsScreen(),
      ),
      SettingsPage.backup => ('backup_settings', const BackupSettingsScreen()),
      SettingsPage.about => ('about', const AboutScreen()),
    };
    return namedRoute(
      name,
      (_) => SettingHighlight(id: highlight, child: page),
    );
  }
}

extension SettingsPlaceUi on SettingsPlace {
  /// Where the place is, as the search shows it under a setting's title: the
  /// pages that lead to it, or its section of the Settings page.
  String path(AppLocalizations l) {
    String inReaderSettings(String page) => '${l.settingsReadingTitle} › $page';
    return switch (this) {
      SettingsPlace.reading => l.settingsSectionReading,
      SettingsPlace.dictionary => l.settingsSectionDictionary,
      SettingsPlace.connectedApps => l.settingsSectionConnectedApps,
      SettingsPlace.appearance => l.settingsSectionAppearance,
      SettingsPlace.general => l.settingsSectionGeneral,
      SettingsPlace.aboutAndFeedback => l.settingsSectionAboutFeedback,
      SettingsPlace.readerSettings => l.settingsReadingTitle,
      SettingsPlace.epub => inReaderSettings(l.settingsReadingSectionEpub),
      SettingsPlace.manga => inReaderSettings(l.settingsReadingSectionManga),
      SettingsPlace.dictionaryPopup => inReaderSettings(
        l.settingsReadingLookupTitle,
      ),
      SettingsPlace.bothReaders => inReaderSettings(l.settingsReadingBothTitle),
      SettingsPlace.downloads => l.downloadsTitle,
      SettingsPlace.backup => l.settingsBackupRestoreTitle,
    };
  }
}

/// A setting's title, as its row shows it, and the other words the search
/// finds it by: what its row says about it, its choices, and names people
/// know it by.
class SettingTexts {
  const SettingTexts(this.title, [this.more = const []]);

  final String title;
  final List<String> more;
}

extension SettingUi on SettingId {
  SettingTexts texts(AppLocalizations l) => switch (this) {
    // Settings
    SettingId.readerSettings => SettingTexts(l.settingsReadingTitle, [
      l.settingsReadingSubtitle,
    ]),
    SettingId.pro => SettingTexts(l.proTitle, [l.settingsProSubtitle]),
    SettingId.manageDictionaries => SettingTexts(l.commonManageDictionaries, [
      l.settingsManageDictionariesSubtitle,
    ]),
    SettingId.downloads => SettingTexts(l.downloadsTitle, [
      l.settingsDownloadsSubtitle,
    ]),
    SettingId.hideEnglishHeadwords => SettingTexts(
      l.settingsFilterRomanLetterEntriesTitle,
      [l.settingsFilterRomanLetterEntriesSubtitle],
    ),
    SettingId.autoFocusSearch => SettingTexts(l.settingsAutoFocusSearchTitle, [
      l.settingsAutoFocusSearchSubtitle,
    ]),
    SettingId.anki => SettingTexts(
      l.settingsAnkiDroidIntegrationTitle(app: ankiAppName),
      [
        l.settingsAnkiDroidIntegrationSubtitle,
        // Its rows depend on the user's Anki, so the page stands for them.
        l.ankidroidSettingsNoteTypeTitle,
        l.ankidroidSettingsTargetDeckTitle,
        l.ankidroidSettingsFieldMappingSection,
        l.ankidroidSettingsDefaultTagsSection,
        if (usesIosAnki) ...[l.ankiBackendAnkiMobile, l.ankiBackendAnkiConnect],
      ],
    ),
    SettingId.wanikani => SettingTexts(l.readerFuriganaWanikani, [
      l.settingsWanikaniSubtitle,
    ]),
    SettingId.bookServers => SettingTexts(l.settingsServerSyncTitle, [
      l.settingsServerSyncSubtitle,
    ]),
    SettingId.theme => SettingTexts(l.settingsThemeTitle, [
      for (final mode in ThemeMode.values) themeModeLabel(l, mode),
      l.settingsThemeSearchWords,
    ]),
    SettingId.pureBlack => SettingTexts(l.settingsPureBlackTitle, [
      l.settingsPureBlackSubtitle,
    ]),
    SettingId.colorTheme => SettingTexts(l.settingsColorThemeTitle, [
      for (final theme in AppColorTheme.values) colorThemeLabel(l, theme),
    ]),
    SettingId.libraryColumns => SettingTexts(l.settingsLibraryColumnsTitle, [
      l.settingsLibraryColumnsAuto,
    ]),
    SettingId.appLanguage => SettingTexts(l.settingsAppLanguageTitle, [
      for (final language in AppLanguage.values) appLanguageLabel(l, language),
    ]),
    SettingId.startupScreen => SettingTexts(l.settingsStartupScreenTitle, [
      for (final screen in StartupScreen.values) startupScreenLabel(l, screen),
    ]),
    SettingId.navigationBar => SettingTexts(l.settingsNavBarTitle, [
      for (final tab in HomeTab.values) tab.label(l),
    ]),
    SettingId.backupAndRestore => SettingTexts(l.settingsBackupRestoreTitle, [
      l.settingsBackupRestoreSubtitle,
    ]),
    SettingId.lowRamMode => SettingTexts(l.settingsLowRamModeTitle, [
      l.settingsLowRamModeSubtitle,
    ]),
    SettingId.sendFeedback => SettingTexts(l.feedbackTitle, [
      l.settingsSendFeedbackSubtitle,
    ]),
    SettingId.rateMekuru => SettingTexts(l.settingsRateMekuruTitle, [
      l.settingsRateMekuruSubtitle,
    ]),
    SettingId.documentation => SettingTexts(l.settingsDocumentationTitle, [
      l.settingsDocumentationSubtitle,
    ]),
    SettingId.aboutMekuru => SettingTexts(l.settingsAboutMekuruTitle, [
      l.settingsAboutMekuruSubtitle,
      l.aboutPrivacyPolicyTitle,
      l.aboutAttributionsTitle,
    ]),

    // Settings › Reader Settings
    SettingId.epub => SettingTexts(l.settingsReadingSectionEpub, [
      l.settingsReadingEpubSubtitle,
    ]),
    SettingId.manga => SettingTexts(l.settingsReadingSectionManga, [
      l.settingsReadingMangaSubtitle,
    ]),
    SettingId.dictionaryPopup => SettingTexts(l.settingsReadingLookupTitle, [
      l.settingsReadingLookupSubtitle,
    ]),
    SettingId.bothReaders => SettingTexts(l.settingsReadingBothTitle, [
      switch (wording) {
        Wording.android => l.settingsReadingBothSubtitle,
        Wording.ios => l.settingsReadingBothSubtitleIos,
      },
    ]),

    // Reader Settings › EPUB
    SettingId.fontSize => SettingTexts(l.settingsFontSizeTitle, [
      l.settingsFontSizeSearchWords,
    ]),
    SettingId.font => SettingTexts(l.settingsFontFamilyTitle, [
      for (final family in builtInReaderFontFamilies)
        readerFontFamilyLabel(l, family),
      l.settingsFontAdd,
    ]),
    SettingId.lineSpacing => SettingTexts(l.settingsLineSpacingTitle),
    SettingId.letterSpacing => SettingTexts(l.settingsLetterSpacingTitle),
    SettingId.colorMode => SettingTexts(l.settingsColorModeTitle, [
      for (final mode in ColorMode.values) colorModeLabel(l, mode),
    ]),
    SettingId.sepiaIntensity => SettingTexts(l.settingsSepiaIntensityTitle),
    SettingId.horizontalMargin => SettingTexts(l.settingsHorizontalMarginTitle),
    SettingId.verticalMargin => SettingTexts(l.settingsVerticalMarginTitle),
    SettingId.scrollView => SettingTexts(l.readerScrollViewTitle, [
      l.readerScrollViewSubtitle,
    ]),
    SettingId.splitVerticalText => SettingTexts(
      l.readerSplitVerticalTextTitle,
      [l.readerSplitVerticalTextSubtitle],
    ),
    SettingId.twoPages => SettingTexts(l.readerTwoPageTitle),
    SettingId.furigana => SettingTexts(l.readerFuriganaTitle, [
      for (final mode in FuriganaMode.values) furiganaModeLabel(l, mode),
    ]),
    SettingId.smallKanaFurigana => SettingTexts(
      l.readerSmallKanaFuriganaTitle,
      [l.readerSmallKanaFuriganaSubtitle],
    ),
    SettingId.swipeSensitivity => SettingTexts(
      l.settingsSwipeSensitivityTitle,
      [l.settingsSwipeSensitivityHint],
    ),
    SettingId.disableLinks => SettingTexts(l.readerDisableLinksTitle, [
      l.readerDisableLinksSubtitle,
    ]),

    // Reader Settings › Manga
    SettingId.viewMode => SettingTexts(l.mangaViewModeTitle, [
      for (final mode in MangaViewMode.values) mangaViewModeLabel(l, mode),
    ]),
    SettingId.readingDirection => SettingTexts(l.readerReadingDirectionTitle, [
      for (final direction in ReaderDirection.values)
        readerDirectionLabel(l, direction),
    ]),
    SettingId.detectSpreads => SettingTexts(l.mangaDetectSpreadsTitle, [
      l.mangaDetectSpreadsSubtitle,
    ]),
    SettingId.mangaBackground => SettingTexts(l.mangaBackgroundTitle, [
      for (final background in MangaBackground.values)
        mangaBackgroundLabel(l, background),
    ]),
    SettingId.whiteThreshold => SettingTexts(l.settingsWhiteThresholdTitle),
    SettingId.pageTurnEdgeZone => SettingTexts(l.mangaPageTurnEdgeZoneTitle, [
      l.mangaPageTurnEdgeZoneSubtitle,
    ]),
    SettingId.customOcrServer => SettingTexts(l.settingsCustomOcrServerTitle, [
      l.settingsCustomOcrServerNotConfigured,
    ]),
    SettingId.debugWordOverlay => SettingTexts(l.mangaDebugWordOverlayTitle, [
      l.mangaDebugWordOverlaySubtitle,
    ]),

    // Reader Settings › Dictionary Popup
    SettingId.lookupFontSize => SettingTexts(l.settingsLookupFontSizeTitle, [
      l.settingsLookupFontSizeHint,
    ]),
    SettingId.transparentLookup => SettingTexts(l.mangaTransparentLookupTitle, [
      l.mangaTransparentLookupSubtitle,
    ]),
    SettingId.sentenceTranslation =>
      SettingTexts(l.settingsSentenceTranslationTitle, [
        for (final mode in SentenceTranslationMode.values)
          sentenceTranslationModeLabel(l, mode),
      ]),
    SettingId.translationModel => SettingTexts(
      l.settingsTranslationModelTitle,
      [l.translationModelStandard, l.translationModelHigh],
    ),

    // Reader Settings › Both Readers
    SettingId.keepScreenOn => SettingTexts(l.settingsKeepScreenOnTitle, [
      l.settingsKeepScreenOnSubtitle,
    ]),
    SettingId.animations => SettingTexts(l.readerAnimationsTitle, [
      l.readerAnimationsSubtitle,
    ]),
    SettingId.volumeButtons => SettingTexts(l.readerVolumeKeysTitle),

    // Downloads
    SettingId.starterPack => SettingTexts(
      l.downloadsRecommendedStarterPackTitle,
      [l.downloadsRecommendedStarterPackSubtitle],
    ),
    SettingId.jitendex => SettingTexts(CatalogDictionary.jitendex.displayName),
    SettingId.kanjidic => SettingTexts(l.downloadsKanjidicTitle, [
      l.downloadsKanjidicDescription,
    ]),
    SettingId.moreDictionaries => SettingTexts(l.catalogTitle, [
      l.catalogEntrySubtitle,
    ]),
    SettingId.kanjiStrokeOrder => SettingTexts(
      l.downloadsKanjiStrokeOrderTitle,
      [l.downloadsKanjiStrokeOrderDescription],
    ),
    SettingId.handwriting => SettingTexts(l.downloadsHandwritingTitle, [
      l.downloadsHandwritingDescription(size: ''),
    ]),
    SettingId.wordFrequency => SettingTexts(
      l.downloadsStarterPackWordFrequency,
      [l.downloadsWordFrequencyDescription, 'JPDB'],
    ),
    SettingId.enhancedFurigana => SettingTexts(
      l.downloadsEnhancedFuriganaTitle,
      [
        l.downloadsEnhancedFuriganaDescription,
        // The switch under it, there once the dictionary is downloaded.
        l.downloadsEnhancedFuriganaUseTitle,
        'UniDic',
      ],
    ),
    SettingId.wordAudio => SettingTexts(l.wordAudioTitle, [
      l.wordAudioDescription,
    ]),
    SettingId.wordAudioPack => SettingTexts(l.wordAudioPackTitle, [
      l.wordAudioPackDescription,
    ]),
    SettingId.standardTranslation => SettingTexts(
      l.downloadsSentenceTranslationTitle,
      [l.downloadsSentenceTranslationSubtitle],
    ),
    SettingId.highQualityTranslation => SettingTexts(
      l.downloadsHighQualityTitle,
      [l.downloadsHighQualitySubtitle],
    ),
    SettingId.mangaOcr => SettingTexts(l.localOcrModelTitle, [
      switch (wording) {
        Wording.android => l.localOcrModelDescription,
        Wording.ios => l.localOcrModelDescriptionIos,
      },
    ]),
    SettingId.scannedBookReader => SettingTexts(l.ndlTextModelTitle, [
      l.ndlTextModelDescription,
    ]),

    // Backup & Restore
    SettingId.createBackup => SettingTexts(l.backupCreateNowTitle, [
      l.backupCreateNowSubtitle,
    ]),
    SettingId.exportBackup => SettingTexts(l.backupExportTitle, [
      l.backupExportSubtitle,
    ]),
    SettingId.autoBackupInterval => SettingTexts(
      l.backupAutoBackupIntervalTitle,
    ),
    SettingId.importBackup => SettingTexts(l.backupImportFileTitle, [
      l.backupImportFileSubtitle,
    ]),
    SettingId.exportFullBackup => SettingTexts(l.backupFullExportTitle),
    SettingId.restoreFullBackup => SettingTexts(l.backupFullRestoreTitle),
  };

  /// Whether the setting has a row here and now. Its page asks this too, so
  /// the search never offers a row that isn't there.
  bool isShown(WidgetRef ref) => switch (this) {
    SettingId.anki => ref.watch(ankidroidAvailableProvider),
    // Both are Android only; for the second see VolumeKeyPageTurn.
    SettingId.lowRamMode || SettingId.volumeButtons => _android,
    SettingId.sepiaIntensity => ref.watch(
      readerSettingsProvider.select((s) => s.colorMode == ColorMode.sepia),
    ),
    SettingId.whiteThreshold || SettingId.customOcrServer => proUnlockedValue(
      ref.watch(proUnlockedProvider),
    ),
    // Low RAM mode, which only Android has, runs none of these models.
    SettingId.standardTranslation ||
    SettingId.highQualityTranslation ||
    SettingId.mangaOcr ||
    SettingId.scannedBookReader when ref.watch(lowRamModeProvider) => false,
    // iOS language packs belong to the system (Settings > Apps > Translate);
    // the Sentence tab asks Apple for them.
    SettingId.standardTranslation => _android,
    SettingId.translationModel ||
    SettingId.highQualityTranslation => GemmaTranslation.supported,
    // On-device scans of books imported from PDFs read long lines with it;
    // on Android only devices that run on-device OCR can use it.
    SettingId.scannedBookReader =>
      !_android || ref.watch(localOcrSupportedProvider).value == true,
    _ => true,
  };
}

bool get _android => defaultTargetPlatform == TargetPlatform.android;

String themeModeLabel(AppLocalizations l10n, ThemeMode mode) => switch (mode) {
  ThemeMode.light => l10n.settingsThemeLight,
  ThemeMode.dark => l10n.settingsThemeDark,
  ThemeMode.system => l10n.settingsThemeSystemDefault,
};

String startupScreenLabel(AppLocalizations l10n, StartupScreen screen) =>
    screen == StartupScreen.lastRead
    ? l10n.settingsStartupScreenLastRead
    : screen.tab.label(l10n);

String appLanguageLabel(AppLocalizations l10n, AppLanguage language) =>
    switch (language) {
      AppLanguage.system => l10n.settingsThemeSystemDefault,
      AppLanguage.english => l10n.settingsAppLanguageEnglish,
      AppLanguage.spanish => l10n.settingsAppLanguageSpanish,
      AppLanguage.indonesian => l10n.settingsAppLanguageIndonesian,
      AppLanguage.russian => l10n.settingsAppLanguageRussian,
      AppLanguage.japanese => l10n.settingsAppLanguageJapanese,
      AppLanguage.simplifiedChinese =>
        l10n.settingsAppLanguageSimplifiedChinese,
    };

String colorThemeLabel(AppLocalizations l10n, AppColorTheme theme) =>
    switch (theme) {
      AppColorTheme.mekuruRed => l10n.settingsColorThemeMekuruRed,
      AppColorTheme.indigo => l10n.settingsColorThemeIndigo,
      AppColorTheme.teal => l10n.settingsColorThemeTeal,
      AppColorTheme.deepPurple => l10n.settingsColorThemeDeepPurple,
      AppColorTheme.blue => l10n.settingsColorThemeBlue,
      AppColorTheme.green => l10n.settingsColorThemeGreen,
      AppColorTheme.orange => l10n.settingsColorThemeOrange,
      AppColorTheme.pink => l10n.settingsColorThemePink,
      AppColorTheme.blueGrey => l10n.settingsColorThemeBlueGrey,
    };
