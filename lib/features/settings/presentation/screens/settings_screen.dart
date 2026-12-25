// ignore_for_file: discarded_futures
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:mekuru/core/config/app_links.dart';
import 'package:mekuru/core/platform/web_link.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/features/manga/presentation/providers/pro_access_provider.dart';
import 'package:mekuru/features/manga/presentation/screens/pro_upgrade_screen.dart';
import 'package:mekuru/features/settings/data/models/setting_id.dart';
import 'package:mekuru/features/settings/data/services/app_settings_storage.dart';
import 'package:mekuru/features/settings/presentation/providers/app_settings_providers.dart';
import 'package:mekuru/features/settings/presentation/screens/feedback_screen.dart';
import 'package:mekuru/features/settings/presentation/widgets/home_tab_ui.dart';
import 'package:mekuru/features/settings/presentation/widgets/low_ram_mode_prompts.dart';
import 'package:mekuru/features/settings/presentation/widgets/setting_anchor.dart';
import 'package:mekuru/features/settings/presentation/widgets/setting_link_row.dart';
import 'package:mekuru/features/settings/presentation/widgets/setting_ui.dart';
import 'package:mekuru/features/settings/presentation/widgets/settings_search_results.dart';
import 'package:mekuru/features/wanikani/presentation/providers/wanikani_providers.dart';
import 'package:mekuru/l10n/generated/app_localizations.dart';
import 'package:mekuru/l10n/l10n.dart';
import 'package:mekuru/shared/theme/app_theme.dart';
import 'package:mekuru/shared/utils/app_routes.dart';
import 'package:mekuru/shared/utils/haptics.dart';
import 'package:mekuru/shared/widgets/app_sheet.dart';
import 'package:mekuru/shared/widgets/search_field.dart';
import 'package:mekuru/shared/widgets/settings/settings_rows.dart';

/// General app settings screen.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  /// What the search field holds. While it holds something, the matching
  /// settings take the place of the sections.
  var _query = '';

  /// Keys the search field, which keeps its own text: a new one is empty.
  var _searchCount = 0;

  final _results = GlobalKey();

  /// The row on this page that a search result led to.
  SettingId? _highlight;

  void _search(String text) => setState(() {
    _query = text.trim();
    _highlight = null;
  });

  /// Brings the sections back: at the row of [highlight], or from the top,
  /// for the list would keep the place it had in the results.
  void _endSearch({SettingId? highlight}) {
    if (highlight == null) {
      Scrollable.of(_results.currentContext!).position.jumpTo(0);
    }
    setState(() {
      _query = '';
      _searchCount++;
      _highlight = highlight;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appLanguage = ref.watch(appLanguageProvider);
    final themeMode = ref.watch(appThemeModeProvider);
    final colorTheme = ref.watch(appColorThemeProvider);
    final libraryColumns = ref.watch(libraryColumnsProvider);
    final homeTabs = ref.watch(homeTabsProvider);
    final isPro = proUnlockedValue(ref.watch(proUnlockedProvider));
    final startupScreen = ref.watch(effectiveStartupScreenProvider);
    final (wanikaniLinked, wanikaniUsername) = ref.watch(
      wanikaniProvider.select((s) => (s.linked, s.snapshot?.username)),
    );
    final primary = Theme.of(context).colorScheme.primary;
    final l10n = context.l10n;

    Widget toggle(
      SettingId id, {
      required IconData icon,
      required String subtitle,
      required bool value,
      required ValueChanged<bool> onChanged,
    }) => SettingAnchor(
      id,
      child: SwitchListTile(
        secondary: Icon(icon, color: primary),
        title: Text(id.texts(l10n).title),
        subtitle: Text(subtitle),
        value: value,
        onChanged: (value) {
          AppHaptics.light();
          onChanged(value);
        },
      ),
    );

    const website = Icon(Icons.open_in_new, size: 20);

    final sections = [
      // The pages people open most come first.
      // ── Reading ──
      SettingsSectionHeader(title: l10n.settingsSectionReading),
      SettingLinkRow(
        SettingId.readerSettings,
        icon: Icons.menu_book_outlined,
        subtitle: l10n.settingsReadingSubtitle,
      ),
      SettingLinkRow(
        SettingId.pro,
        icon: Icons.shopping_bag_outlined,
        subtitle: isPro ? l10n.proActiveTitle : l10n.settingsProSubtitle,
        onTap: _openPro,
      ),
      const Divider(),

      // ── Dictionary ──
      SettingsSectionHeader(title: l10n.settingsSectionDictionary),
      SettingLinkRow(
        SettingId.manageDictionaries,
        icon: Icons.book_outlined,
        subtitle: l10n.settingsManageDictionariesSubtitle,
      ),
      SettingLinkRow(
        SettingId.downloads,
        icon: Icons.download_outlined,
        subtitle: l10n.settingsDownloadsSubtitle,
      ),
      toggle(
        SettingId.hideEnglishHeadwords,
        icon: Icons.abc,
        subtitle: l10n.settingsFilterRomanLetterEntriesSubtitle,
        value: ref.watch(filterRomanLettersProvider),
        onChanged: ref.read(filterRomanLettersProvider.notifier).setFilter,
      ),
      toggle(
        SettingId.autoFocusSearch,
        icon: Icons.keyboard_outlined,
        subtitle: l10n.settingsAutoFocusSearchSubtitle,
        value: ref.watch(autoFocusSearchProvider),
        onChanged: ref.read(autoFocusSearchProvider.notifier).setAutoFocus,
      ),
      const Divider(),

      // ── Connected apps ──
      SettingsSectionHeader(title: l10n.settingsSectionConnectedApps),
      if (SettingId.anki.isShown(ref))
        SettingLinkRow(
          SettingId.anki,
          icon: Icons.electric_bolt_outlined,
          subtitle: l10n.settingsAnkiDroidIntegrationSubtitle,
        ),
      SettingLinkRow(
        SettingId.wanikani,
        icon: Icons.link,
        subtitle: wanikaniLinked
            ? l10n.settingsWanikaniLinkedAs(username: wanikaniUsername ?? '')
            : l10n.settingsWanikaniSubtitle,
      ),
      SettingLinkRow(
        SettingId.bookServers,
        icon: Icons.dns_outlined,
        subtitle: l10n.settingsServerSyncSubtitle,
      ),
      const Divider(),

      // ── Appearance ──
      SettingsSectionHeader(title: l10n.settingsSectionAppearance),
      SettingLinkRow(
        SettingId.theme,
        icon: _themeModeIcon(themeMode),
        subtitle: themeModeLabel(l10n, themeMode),
        onTap: () => _showThemeModePicker(themeMode),
      ),
      toggle(
        SettingId.pureBlack,
        icon: Icons.contrast,
        subtitle: l10n.settingsPureBlackSubtitle,
        value: ref.watch(pureBlackProvider),
        onChanged: ref.read(pureBlackProvider.notifier).setPureBlack,
      ),
      SettingLinkRow(
        SettingId.colorTheme,
        icon: Icons.palette_outlined,
        iconColor: colorTheme.seedColor,
        subtitle: colorThemeLabel(l10n, colorTheme),
        onTap: () => _showColorThemePicker(colorTheme),
      ),
      SettingLinkRow(
        SettingId.libraryColumns,
        icon: Icons.grid_view_outlined,
        subtitle: _libraryColumnsLabel(l10n, libraryColumns),
        onTap: () => showSettingsOptionPickerSheet(
          context: context,
          title: l10n.settingsLibraryColumnsTitle,
          values: libraryColumnChoices,
          selected: libraryColumns,
          labelOf: (columns) => _libraryColumnsLabel(l10n, columns),
          onSelected: ref.read(libraryColumnsProvider.notifier).setColumns,
        ),
      ),
      const Divider(),

      // ── General ──
      SettingsSectionHeader(title: l10n.settingsSectionGeneral),
      SettingLinkRow(
        SettingId.appLanguage,
        icon: Icons.translate_outlined,
        subtitle: _currentAppLanguageLabel(
          l10n,
          appLanguage,
          Localizations.localeOf(context),
        ),
        onTap: () => _showAppLanguagePicker(appLanguage),
      ),
      SettingLinkRow(
        SettingId.startupScreen,
        icon: Icons.home_outlined,
        subtitle: startupScreenLabel(l10n, startupScreen),
        onTap: () => _showStartupScreenPicker(startupScreen),
      ),
      SettingLinkRow(
        SettingId.navigationBar,
        icon: Icons.call_to_action_outlined,
        subtitle: homeTabs.visible
            .map((tab) => tab.label(l10n))
            .join(l10n.commonListSeparator),
      ),
      SettingLinkRow(
        SettingId.backupAndRestore,
        icon: Icons.backup_outlined,
        subtitle: l10n.settingsBackupRestoreSubtitle,
      ),
      if (SettingId.lowRamMode.isShown(ref))
        toggle(
          SettingId.lowRamMode,
          icon: Icons.memory_outlined,
          subtitle: l10n.settingsLowRamModeSubtitle,
          value: ref.watch(lowRamModeProvider),
          onChanged: (value) =>
              setLowRamMode(context, ref, on: value, source: 'settings'),
        ),
      const Divider(),

      // ── Hidden tabs: the pages the bar no longer leads to ──
      if (homeTabs.missingPages.isNotEmpty) ...[
        SettingsSectionHeader(title: l10n.settingsSectionHiddenTabs),
        for (final tab in homeTabs.missingPages)
          ListTile(
            leading: Icon(tab.icon, color: primary),
            title: Text(tab.pageTitle(l10n)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              AppHaptics.light();
              Navigator.of(context).push(tab.pageRoute());
            },
          ),
        const Divider(),
      ],

      // ── Feedback & About ──
      SettingsSectionHeader(title: l10n.settingsSectionAboutFeedback),
      SettingLinkRow(
        SettingId.sendFeedback,
        icon: Icons.feedback_outlined,
        subtitle: l10n.settingsSendFeedbackSubtitle,
        onTap: _sendFeedback,
      ),
      SettingLinkRow(
        SettingId.rateMekuru,
        icon: Icons.star_outline,
        subtitle: l10n.settingsRateMekuruSubtitle,
        trailing: website,
        onTap: () => InAppReview.instance.openStoreListing(
          appStoreId: AppLinks.appStoreId,
        ),
      ),
      SettingLinkRow(
        SettingId.documentation,
        icon: Icons.menu_book_outlined,
        subtitle: l10n.settingsDocumentationSubtitle,
        trailing: website,
        onTap: () => openWebLink(AppLinks.documentation),
      ),
      SettingLinkRow(
        SettingId.aboutMekuru,
        icon: Icons.info_outline,
        subtitle: l10n.settingsAboutMekuruSubtitle,
      ),
      const SizedBox(height: 16),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: PopScope(
        // Android's Back ends a search before it leaves. Not on iOS, where
        // this would switch off the swipe back, and not from a hidden tab,
        // whose search would hold up Back on the tab that shows.
        canPop:
            _query.isEmpty ||
            defaultTargetPlatform != TargetPlatform.android ||
            !Visibility.of(context),
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          // As a tab, the page is asked before the keyboard: it takes over
          // Back only once something is typed, and Android asks the last to
          // come first. The view's own inset, since the shell's Scaffold
          // hides it from its tabs.
          if (View.of(context).viewInsets.bottom > 0) {
            FocusManager.instance.primaryFocus?.unfocus();
          } else {
            _endSearch();
          }
        },
        child: SettingHighlight(
          id: _highlight,
          child: Builder(
            builder: (context) => ListView(
              scrollCacheExtent: SettingHighlight.cacheExtentOf(context),
              children: [
                SearchField(
                  key: ValueKey(_searchCount),
                  initialText: _query,
                  hintText: l10n.settingsSearchHint,
                  onChanged: _search,
                ),
                if (_query.isEmpty)
                  ...sections
                else
                  SettingsSearchResults(
                    key: _results,
                    query: _query,
                    onOpen: _openResult,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Helpers ──

  /// Opens what a search result stands for: the page its row leads to, or
  /// the page the row is on, scrolled to it.
  void _openResult(SettingId id) {
    AppHaptics.light();
    // The setting only, never what was typed.
    logUsage('settings.search_result_opened', attrs: {'setting': id.name});
    // Or the keyboard comes back with the results.
    FocusManager.instance.primaryFocus?.unfocus();
    switch (id) {
      case SettingId.pro:
        _openPro();
      case SettingId.sendFeedback:
        _sendFeedback();
      case SettingId(:final opens?):
        Navigator.of(context).push(opens.route());
      case SettingId(place: SettingsPlace(:final page?)):
        Navigator.of(context).push(page.route(highlight: id));
      case _:
        _endSearch(highlight: id);
    }
  }

  Future<void> _openPro() => openProUpgrade(context, source: 'settings');

  Future<void> _sendFeedback() async {
    final sent = await Navigator.of(
      context,
    ).push<bool>(namedRoute('feedback', (_) => const FeedbackScreen()));
    if (!mounted || sent == null) return;
    final l10n = context.l10n;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          sent ? l10n.settingsFeedbackThanks : l10n.settingsFeedbackFailed,
        ),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: sent ? 2 : 3),
      ),
    );
  }

  static IconData _themeModeIcon(ThemeMode mode) => switch (mode) {
    ThemeMode.light => Icons.light_mode,
    ThemeMode.dark => Icons.dark_mode,
    ThemeMode.system => Icons.brightness_auto,
  };

  static String _currentAppLanguageLabel(
    AppLocalizations l10n,
    AppLanguage language,
    Locale resolvedLocale,
  ) {
    return switch (language) {
      AppLanguage.system => l10n.settingsAppLanguageSystemValue(
        language: _resolvedAppLanguageLabel(l10n, resolvedLocale),
      ),
      _ => appLanguageLabel(l10n, language),
    };
  }

  static String _resolvedAppLanguageLabel(
    AppLocalizations l10n,
    Locale locale,
  ) {
    return switch (locale.languageCode) {
      'es' => l10n.settingsAppLanguageSpanish,
      'id' => l10n.settingsAppLanguageIndonesian,
      'ja' => l10n.settingsAppLanguageJapanese,
      'ru' => l10n.settingsAppLanguageRussian,
      'zh' => l10n.settingsAppLanguageSimplifiedChinese,
      _ => l10n.settingsAppLanguageEnglish,
    };
  }

  static String _libraryColumnsLabel(AppLocalizations l10n, int columns) =>
      columns == 0 ? l10n.settingsLibraryColumnsAuto : '$columns';

  void _showThemeModePicker(ThemeMode currentMode) {
    final l10n = context.l10n;

    showSettingsOptionPickerSheet(
      context: context,
      title: l10n.settingsThemeTitle,
      values: ThemeMode.values,
      selected: currentMode,
      labelOf: (mode) => themeModeLabel(l10n, mode),
      iconOf: _themeModeIcon,
      onSelected: (mode) =>
          ref.read(appThemeModeProvider.notifier).setThemeMode(mode),
    );
  }

  void _showAppLanguagePicker(AppLanguage currentLanguage) {
    final l10n = context.l10n;

    showSettingsOptionPickerSheet(
      context: context,
      title: l10n.settingsAppLanguageTitle,
      values: AppLanguage.values,
      selected: currentLanguage,
      labelOf: (language) => appLanguageLabel(l10n, language),
      onSelected: (language) =>
          ref.read(appLanguageProvider.notifier).setAppLanguage(language),
    );
  }

  void _showColorThemePicker(AppColorTheme currentTheme) {
    final l10n = context.l10n;

    showAppSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.8,
        expand: false,
        builder: (_, scrollController) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                l10n.settingsColorThemeTitle,
                style: Theme.of(sheetContext).textTheme.titleMedium,
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                controller: scrollController,
                children: [
                  for (final option in AppColorTheme.values)
                    ListTile(
                      leading: Icon(Icons.circle, color: option.seedColor),
                      title: Text(colorThemeLabel(l10n, option)),
                      trailing: currentTheme == option
                          ? Icon(
                              Icons.check,
                              color: Theme.of(context).colorScheme.primary,
                            )
                          : null,
                      onTap: () {
                        AppHaptics.medium();
                        ref
                            .read(appColorThemeProvider.notifier)
                            .setColorTheme(option);
                        Navigator.of(sheetContext).pop();
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showStartupScreenPicker(StartupScreen current) {
    final l10n = context.l10n;

    showSettingsOptionPickerSheet(
      context: context,
      title: l10n.settingsStartupScreenTitle,
      // Only the tabs the bar shows, in its order.
      values: [
        ...ref.read(homeTabsProvider).visible.map(StartupScreen.forTab),
        StartupScreen.lastRead,
      ],
      selected: current,
      labelOf: (option) => startupScreenLabel(l10n, option),
      iconOf: _startupScreenIcon,
      onSelected: (option) =>
          ref.read(startupScreenProvider.notifier).setStartupScreen(option),
    );
  }

  static IconData _startupScreenIcon(StartupScreen screen) =>
      screen == StartupScreen.lastRead
      ? Icons.menu_book_outlined
      : screen.tab.icon;
}
