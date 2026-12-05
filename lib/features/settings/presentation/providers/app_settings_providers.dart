import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/features/settings/data/models/home_tab_layout.dart';
import 'package:mekuru/features/settings/data/services/ocr_server_config.dart'
    as ocr_server_config;
import 'package:mekuru/features/settings/data/services/app_settings_storage.dart';
import 'package:mekuru/shared/theme/app_theme.dart';

/// Provider for the app settings storage service.
final appSettingsStorageProvider = Provider<AppSettingsStorage>((ref) {
  return SharedPreferencesAppSettingsStorage();
});

/// Manages the app-wide language preference.
class AppLanguageNotifier extends Notifier<AppLanguage> {
  bool _hasLoadedPersistedSettings = false;

  @override
  AppLanguage build() => PreloadedAppSettings.initialAppLanguage;

  /// Load persisted app language from storage (called once).
  Future<void> loadPersistedSettings() async {
    if (_hasLoadedPersistedSettings) return;
    _hasLoadedPersistedSettings = true;

    final persisted = await ref
        .read(appSettingsStorageProvider)
        .loadAppLanguage();
    if (persisted != null) {
      state = persisted;
      PreloadedAppSettings.setAppLanguageFromValue(persisted.storageValue);
    }
  }

  /// Set app language and persist to storage.
  void setAppLanguage(AppLanguage language) {
    state = language;
    PreloadedAppSettings.setAppLanguageFromValue(language.storageValue);
    unawaited(ref.read(appSettingsStorageProvider).saveAppLanguage(language));
  }
}

/// Provider for the app language preference.
final appLanguageProvider = NotifierProvider<AppLanguageNotifier, AppLanguage>(
  AppLanguageNotifier.new,
);

/// Manages the app-wide theme mode.
class AppThemeNotifier extends Notifier<ThemeMode> {
  bool _hasLoadedPersistedSettings = false;

  @override
  ThemeMode build() => PreloadedAppSettings.initialThemeMode;

  /// Load persisted theme mode from storage (called once).
  Future<void> loadPersistedSettings() async {
    if (_hasLoadedPersistedSettings) return;
    _hasLoadedPersistedSettings = true;

    final persisted = await ref
        .read(appSettingsStorageProvider)
        .loadThemeMode();
    if (persisted != null) {
      state = persisted;
      PreloadedAppSettings.setThemeModeFromName(persisted.name);
    }
  }

  /// Set theme mode and persist to storage.
  void setThemeMode(ThemeMode mode) {
    state = mode;
    PreloadedAppSettings.setThemeModeFromName(mode.name);
    unawaited(ref.read(appSettingsStorageProvider).saveThemeMode(mode));
  }
}

/// Provider for the app theme mode.
final appThemeModeProvider = NotifierProvider<AppThemeNotifier, ThemeMode>(
  AppThemeNotifier.new,
);

/// Pure black dark theme, for AMOLED screens: black backgrounds in the
/// dark app theme and on the EPUB reader's dark pages. Off by default.
class PureBlackNotifier extends Notifier<bool> {
  bool _hasLoadedPersistedSettings = false;

  @override
  bool build() => PreloadedAppSettings.initialPureBlack;

  /// Load persisted setting from storage (called once).
  Future<void> loadPersistedSettings() async {
    if (_hasLoadedPersistedSettings) return;
    _hasLoadedPersistedSettings = true;

    final persisted = await ref
        .read(appSettingsStorageProvider)
        .loadPureBlack();
    if (persisted != null) {
      state = persisted;
      PreloadedAppSettings.initialPureBlack = persisted;
    }
  }

  /// Set the value and persist to storage.
  void setPureBlack(bool value) {
    state = value;
    PreloadedAppSettings.initialPureBlack = value;
    unawaited(ref.read(appSettingsStorageProvider).savePureBlack(value));
  }
}

/// Provider for the pure black dark theme.
final pureBlackProvider = NotifierProvider<PureBlackNotifier, bool>(
  PureBlackNotifier.new,
);

/// Manages the lookup bottom sheet font size.
class LookupFontSizeNotifier extends Notifier<double> {
  static const double defaultSize = 16.0;
  static const double minSize = 12.0;
  static const double maxSize = 32.0;

  /// Slider stops, one per point.
  static const int divisions = (maxSize - minSize) ~/ 1;

  bool _hasLoadedPersistedSettings = false;

  @override
  double build() => defaultSize;

  /// Load persisted font size from storage (called once).
  Future<void> loadPersistedSettings() async {
    if (_hasLoadedPersistedSettings) return;
    _hasLoadedPersistedSettings = true;

    final persisted = await ref
        .read(appSettingsStorageProvider)
        .loadLookupFontSize();
    if (persisted != null) {
      state = persisted.clamp(minSize, maxSize);
    }
  }

  /// Set font size and persist to storage.
  void setFontSize(double size) {
    state = size.clamp(minSize, maxSize);
    unawaited(ref.read(appSettingsStorageProvider).saveLookupFontSize(state));
  }
}

/// Provider for the lookup font size.
final lookupFontSizeProvider = NotifierProvider<LookupFontSizeNotifier, double>(
  LookupFontSizeNotifier.new,
);

/// Manages the dictionary search history.
class SearchHistoryNotifier extends Notifier<List<String>> {
  static const int maxEntries = 20;
  bool _hasLoadedPersistedSettings = false;

  @override
  List<String> build() => [];

  /// Load persisted search history from storage (called once).
  Future<void> loadPersistedSettings() async {
    if (_hasLoadedPersistedSettings) return;
    _hasLoadedPersistedSettings = true;

    final persisted = await ref
        .read(appSettingsStorageProvider)
        .loadSearchHistory();
    if (persisted.isNotEmpty) {
      state = persisted;
    }
  }

  /// Add a search term to history (most recent first, deduplicated).
  void addSearch(String term) {
    final trimmed = term.trim();
    if (trimmed.isEmpty) return;
    // Already at the head — no list change, no persistence write.
    if (state.isNotEmpty && state.first == trimmed) return;

    final updated = [trimmed, ...state.where((s) => s != trimmed)];
    if (updated.length > maxEntries) {
      state = updated.sublist(0, maxEntries);
    } else {
      state = updated;
    }
    unawaited(ref.read(appSettingsStorageProvider).saveSearchHistory(state));
  }

  /// Remove a single search term from history.
  void removeSearch(String term) {
    state = state.where((s) => s != term).toList();
    unawaited(ref.read(appSettingsStorageProvider).saveSearchHistory(state));
  }

  /// Clear all search history.
  void clearAll() {
    state = [];
    unawaited(ref.read(appSettingsStorageProvider).saveSearchHistory(state));
  }
}

/// Provider for the dictionary search history.
final searchHistoryProvider =
    NotifierProvider<SearchHistoryNotifier, List<String>>(
      SearchHistoryNotifier.new,
    );

/// Manages the filter for hiding dictionary entries with Roman letters.
class FilterRomanLettersNotifier extends Notifier<bool> {
  bool _hasLoadedPersistedSettings = false;

  @override
  bool build() => false;

  /// Load persisted setting from storage (called once).
  Future<void> loadPersistedSettings() async {
    if (_hasLoadedPersistedSettings) return;
    _hasLoadedPersistedSettings = true;

    final persisted = await ref
        .read(appSettingsStorageProvider)
        .loadFilterRomanLetters();
    if (persisted != null) {
      state = persisted;
    }
  }

  /// Set the filter value and persist to storage.
  void setFilter(bool value) {
    state = value;
    unawaited(
      ref.read(appSettingsStorageProvider).saveFilterRomanLetters(value),
    );
  }
}

/// Provider for the Roman letter filter setting.
final filterRomanLettersProvider =
    NotifierProvider<FilterRomanLettersNotifier, bool>(
      FilterRomanLettersNotifier.new,
    );

/// Which screen the app opens to on cold start. Stored by name, so never
/// rename one.
enum StartupScreen {
  library,
  dictionary,
  lastRead,
  vocabulary,
  you,
  recent,
  stats,
  freeBooks,
  settings;

  /// The tab selected at launch: the one of the same name, or Library under
  /// the last-read book.
  HomeTab get tab =>
      this == lastRead ? HomeTab.library : HomeTab.values.byName(name);

  static StartupScreen forTab(HomeTab tab) => values.byName(tab.name);
}

/// Manages the startup screen preference.
class StartupScreenNotifier extends Notifier<StartupScreen> {
  bool _hasLoadedPersistedSettings = false;
  bool _doneLoading = false;

  /// Whether the persisted value has been loaded from storage.
  bool get hasLoaded => _doneLoading;

  @override
  StartupScreen build() => StartupScreen.library;

  /// Load persisted startup screen from storage (called once).
  Future<void> loadPersistedSettings() async {
    if (_hasLoadedPersistedSettings) return;
    _hasLoadedPersistedSettings = true;

    final persisted = await ref
        .read(appSettingsStorageProvider)
        .loadStartupScreen();
    if (persisted != null) {
      state = StartupScreen.values.firstWhere(
        (e) => e.name == persisted,
        orElse: () => StartupScreen.library,
      );
    }
    _doneLoading = true;
  }

  /// Set the startup screen and persist to storage.
  void setStartupScreen(StartupScreen screen) {
    state = screen;
    unawaited(
      ref.read(appSettingsStorageProvider).saveStartupScreen(screen.name),
    );
  }
}

/// Provider for the startup screen setting.
final startupScreenProvider =
    NotifierProvider<StartupScreenNotifier, StartupScreen>(
      StartupScreenNotifier.new,
    );

/// The bottom bar's tabs: their order, and which are hidden.
class HomeTabsNotifier extends Notifier<HomeTabLayout> {
  bool _hasLoadedPersistedSettings = false;

  @override
  HomeTabLayout build() =>
      HomeTabLayout.decode(PreloadedAppSettings.initialHomeTabs);

  /// Load the persisted layout from storage (called once).
  Future<void> loadPersistedSettings() async {
    if (_hasLoadedPersistedSettings) return;
    _hasLoadedPersistedSettings = true;

    state = HomeTabLayout.decode(
      await ref.read(appSettingsStorageProvider).loadHomeTabs(),
    );
  }

  /// Set and persist the layout. A startup screen whose tab this hides goes
  /// back to Library.
  void setLayout(HomeTabLayout layout) {
    state = layout;
    unawaited(
      ref.read(appSettingsStorageProvider).saveHomeTabs(layout.encode()),
    );
    if (!layout.visible.contains(ref.read(startupScreenProvider).tab)) {
      ref
          .read(startupScreenProvider.notifier)
          .setStartupScreen(StartupScreen.library);
    }
  }
}

final homeTabsProvider = NotifierProvider<HomeTabsNotifier, HomeTabLayout>(
  HomeTabsNotifier.new,
);

/// The startup screen the app opens: Library while the chosen one's tab is
/// hidden (a restore can leave it so).
final effectiveStartupScreenProvider = Provider<StartupScreen>((ref) {
  final screen = ref.watch(startupScreenProvider);
  return ref.watch(homeTabsProvider).visible.contains(screen.tab)
      ? screen
      : StartupScreen.library;
});

/// What the lookup sheet's Sentence tab does.
enum SentenceTranslationMode { shown, hidden, off }

/// Manages the Sentence tab of the lookup sheet.
class SentenceTranslationModeNotifier
    extends Notifier<SentenceTranslationMode> {
  bool _hasLoadedPersistedSettings = false;

  @override
  SentenceTranslationMode build() => SentenceTranslationMode.shown;

  /// Load persisted mode from storage (called once).
  Future<void> loadPersistedSettings() async {
    if (_hasLoadedPersistedSettings) return;
    _hasLoadedPersistedSettings = true;

    final persisted = await ref
        .read(appSettingsStorageProvider)
        .loadSentenceTranslationMode();
    state =
        SentenceTranslationMode.values.asNameMap()[persisted] ??
        SentenceTranslationMode.shown;
  }

  /// Set the mode and persist to storage.
  void setMode(SentenceTranslationMode mode) {
    state = mode;
    unawaited(
      ref
          .read(appSettingsStorageProvider)
          .saveSentenceTranslationMode(mode.name),
    );
  }
}

/// Provider for the Sentence tab setting.
final sentenceTranslationModeProvider =
    NotifierProvider<SentenceTranslationModeNotifier, SentenceTranslationMode>(
      SentenceTranslationModeNotifier.new,
    );

/// Which engine the Sentence tab uses on Android: Mozilla (standard) or
/// Gemma 4 (high), once downloaded.
enum TranslationModelChoice { standard, high }

class TranslationModelNotifier extends Notifier<TranslationModelChoice> {
  bool _hasLoadedPersistedSettings = false;

  @override
  TranslationModelChoice build() => TranslationModelChoice.standard;

  Future<void> loadPersistedSettings() async {
    if (_hasLoadedPersistedSettings) return;
    _hasLoadedPersistedSettings = true;
    final persisted = await ref
        .read(appSettingsStorageProvider)
        .loadTranslationModel();
    state =
        TranslationModelChoice.values.asNameMap()[persisted] ??
        TranslationModelChoice.standard;
  }

  void setChoice(TranslationModelChoice choice) {
    state = choice;
    unawaited(
      ref.read(appSettingsStorageProvider).saveTranslationModel(choice.name),
    );
  }
}

final translationModelProvider =
    NotifierProvider<TranslationModelNotifier, TranslationModelChoice>(
      TranslationModelNotifier.new,
    );

/// Manages whether the dictionary search field auto-focuses on load.
class AutoFocusSearchNotifier extends Notifier<bool> {
  bool _hasLoadedPersistedSettings = false;

  @override
  bool build() => true;

  /// Load persisted setting from storage (called once).
  Future<void> loadPersistedSettings() async {
    if (_hasLoadedPersistedSettings) return;
    _hasLoadedPersistedSettings = true;

    final persisted = await ref
        .read(appSettingsStorageProvider)
        .loadAutoFocusSearch();
    if (persisted != null) {
      state = persisted;
    }
  }

  /// Set the value and persist to storage.
  void setAutoFocus(bool value) {
    state = value;
    unawaited(ref.read(appSettingsStorageProvider).saveAutoFocusSearch(value));
  }
}

/// Provider for the auto-focus search setting.
final autoFocusSearchProvider = NotifierProvider<AutoFocusSearchNotifier, bool>(
  AutoFocusSearchNotifier.new,
);

// ──────────────── Library columns ────────────────

/// What the Library Columns setting offers. 0 is Auto: the grid picks by
/// platform and width (`libraryGridColumns`).
const libraryColumnChoices = [0, 2, 3, 4, 5, 6];

class LibraryColumnsNotifier extends Notifier<int> {
  bool _hasLoadedPersistedSettings = false;

  @override
  int build() => 0;

  Future<void> loadPersistedSettings() async {
    if (_hasLoadedPersistedSettings) return;
    _hasLoadedPersistedSettings = true;

    final persisted = await ref
        .read(appSettingsStorageProvider)
        .loadLibraryColumns();
    // A restored backup can hold anything; only a choice reaches the grid.
    if (libraryColumnChoices.contains(persisted)) state = persisted!;
  }

  void setColumns(int columns) {
    state = columns;
    unawaited(ref.read(appSettingsStorageProvider).saveLibraryColumns(columns));
  }
}

final libraryColumnsProvider = NotifierProvider<LibraryColumnsNotifier, int>(
  LibraryColumnsNotifier.new,
);

/// Low RAM mode (Android): Mekuru keeps less in memory, for e-ink readers
/// and devices with 4 GB of RAM or less. Starts from the value `main`
/// preloaded, so the first frame already follows it. Off by default.
class LowRamModeNotifier extends Notifier<bool> {
  bool _hasLoadedPersistedSettings = false;

  @override
  bool build() => PreloadedAppSettings.initialLowRamMode;

  /// Load persisted setting from storage (called once).
  Future<void> loadPersistedSettings() async {
    if (_hasLoadedPersistedSettings) return;
    _hasLoadedPersistedSettings = true;

    final persisted = await ref
        .read(appSettingsStorageProvider)
        .loadLowRamMode();
    if (persisted != null) {
      state = persisted;
    }
    setUsageTag('low_ram_mode', '$state');
  }

  /// Set the value and persist to storage.
  Future<void> setLowRamMode(bool value) async {
    state = value;
    setUsageTag('low_ram_mode', '$value');
    await ref.read(appSettingsStorageProvider).saveLowRamMode(value);
  }
}

/// Provider for Low RAM mode.
final lowRamModeProvider = NotifierProvider<LowRamModeNotifier, bool>(
  LowRamModeNotifier.new,
);

/// Manages the white threshold used for future manga auto-crop scans.
class AutoCropWhiteThresholdNotifier extends Notifier<int> {
  static const int defaultThreshold = 240;
  static const int minThreshold = 200;
  static const int maxThreshold = 255;

  bool _hasLoadedPersistedSettings = false;

  @override
  int build() => defaultThreshold;

  Future<void> loadPersistedSettings() async {
    if (_hasLoadedPersistedSettings) return;
    _hasLoadedPersistedSettings = true;

    final persisted = await ref
        .read(appSettingsStorageProvider)
        .loadAutoCropWhiteThreshold();
    if (persisted != null) {
      state = persisted.clamp(minThreshold, maxThreshold);
    }
  }

  void setThreshold(double value) {
    final next = value.round().clamp(minThreshold, maxThreshold);
    state = next;
    unawaited(
      ref.read(appSettingsStorageProvider).saveAutoCropWhiteThreshold(next),
    );
  }
}

final autoCropWhiteThresholdProvider =
    NotifierProvider<AutoCropWhiteThresholdNotifier, int>(
      AutoCropWhiteThresholdNotifier.new,
    );

/// Manages the app color theme selection.
class AppColorThemeNotifier extends Notifier<AppColorTheme> {
  bool _hasLoadedPersistedSettings = false;

  @override
  AppColorTheme build() {
    final name = PreloadedAppSettings.initialColorThemeName;
    if (name == null) return AppColorTheme.mekuruRed;
    return AppColorTheme.values.firstWhere(
      (e) => e.name == name,
      orElse: () => AppColorTheme.mekuruRed,
    );
  }

  /// Load persisted color theme from storage (called once).
  Future<void> loadPersistedSettings() async {
    if (_hasLoadedPersistedSettings) return;
    _hasLoadedPersistedSettings = true;

    final persisted = await ref
        .read(appSettingsStorageProvider)
        .loadColorTheme();
    if (persisted != null) {
      final restoredTheme = AppColorTheme.values.firstWhere(
        (e) => e.name == persisted,
        orElse: () => AppColorTheme.mekuruRed,
      );
      state = restoredTheme;
      PreloadedAppSettings.setColorThemeName(restoredTheme.name);
    }
  }

  /// Set color theme and persist to storage.
  void setColorTheme(AppColorTheme theme) {
    state = theme;
    PreloadedAppSettings.setColorThemeName(theme.name);
    unawaited(ref.read(appSettingsStorageProvider).saveColorTheme(theme.name));
  }
}

/// Provider for the app color theme.
final appColorThemeProvider =
    NotifierProvider<AppColorThemeNotifier, AppColorTheme>(
      AppColorThemeNotifier.new,
    );

/// Manages the OCR server URL.
class OcrServerUrlNotifier extends Notifier<String> {
  static const defaultUrl = ocr_server_config.defaultOcrServerUrl;
  bool _hasLoadedPersistedSettings = false;

  @override
  String build() => defaultUrl;

  Future<void> loadPersistedSettings() async {
    if (_hasLoadedPersistedSettings) return;
    _hasLoadedPersistedSettings = true;

    final persisted = await ref
        .read(appSettingsStorageProvider)
        .loadOcrServerUrl();
    final normalized = ocr_server_config.normalizeOcrServerUrl(persisted ?? '');
    if (normalized.isNotEmpty) {
      state = normalized;
    }
    if (persisted != null && normalized != persisted) {
      unawaited(
        ref.read(appSettingsStorageProvider).saveOcrServerUrl(normalized),
      );
    }
  }

  void setUrl(String url) {
    final normalized = ocr_server_config.normalizeOcrServerUrl(url);
    state = normalized;
    unawaited(
      ref.read(appSettingsStorageProvider).saveOcrServerUrl(normalized),
    );
  }
}

String normalizeOcrServerUrl(String url) {
  return ocr_server_config.normalizeOcrServerUrl(url);
}

bool isBuiltInOcrServerUrl(String url) {
  return ocr_server_config.isBuiltInOcrServerUrl(url);
}

bool isUnsetOrBuiltInOcrServerUrl(String url) {
  return ocr_server_config.isUnsetOrBuiltInOcrServerUrl(url);
}

/// Provider for the OCR server URL.
final ocrServerUrlProvider = NotifierProvider<OcrServerUrlNotifier, String>(
  OcrServerUrlNotifier.new,
);

/// Whether the custom OCR server's certificate may be self-signed (or
/// otherwise untrusted). Off by default.
class OcrServerAllowSelfSignedNotifier extends Notifier<bool> {
  bool _hasLoadedPersistedSettings = false;

  @override
  bool build() => false;

  /// Load persisted setting from storage (called once).
  Future<void> loadPersistedSettings() async {
    if (_hasLoadedPersistedSettings) return;
    _hasLoadedPersistedSettings = true;

    final persisted = await ref
        .read(appSettingsStorageProvider)
        .loadOcrServerAllowSelfSigned();
    if (persisted != null) {
      state = persisted;
    }
  }

  /// Set the value and persist to storage.
  Future<void> setAllowSelfSigned(bool value) async {
    state = value;
    await ref
        .read(appSettingsStorageProvider)
        .saveOcrServerAllowSelfSigned(value);
  }
}

/// Provider for the custom OCR server's "accept self-signed certificate".
final ocrServerAllowSelfSignedProvider =
    NotifierProvider<OcrServerAllowSelfSignedNotifier, bool>(
      OcrServerAllowSelfSignedNotifier.new,
    );

/// Whether the user has opted into the optional UniDic-lite furigana
/// dictionary. Independent of whether the dict files have been downloaded
/// — toggling this on without the files present leaves MecabService on
/// IPADIC until the download completes.
class EnhancedFuriganaDictEnabledNotifier extends Notifier<bool> {
  bool _hasLoadedPersistedSettings = false;

  @override
  bool build() => false;

  Future<void> loadPersistedSettings() async {
    if (_hasLoadedPersistedSettings) return;
    _hasLoadedPersistedSettings = true;

    final persisted = await ref
        .read(appSettingsStorageProvider)
        .loadEnhancedFuriganaDictEnabled();
    if (persisted != null) {
      state = persisted;
    }
  }

  void setEnabled(bool value) {
    state = value;
    unawaited(
      ref
          .read(appSettingsStorageProvider)
          .saveEnhancedFuriganaDictEnabled(value),
    );
  }
}

final enhancedFuriganaDictEnabledProvider =
    NotifierProvider<EnhancedFuriganaDictEnabledNotifier, bool>(
      EnhancedFuriganaDictEnabledNotifier.new,
    );
