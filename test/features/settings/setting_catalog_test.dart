import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/features/backup/presentation/providers/backup_providers.dart';
import 'package:mekuru/features/manga/presentation/providers/local_ocr_providers.dart';
import 'package:mekuru/features/manga/presentation/providers/pro_access_provider.dart';
import 'package:mekuru/features/reader/data/models/reader_settings.dart';
import 'package:mekuru/features/reader/data/services/sentence_translation.dart';
import 'package:mekuru/features/reader/presentation/providers/gemma_download_provider.dart';
import 'package:mekuru/features/reader/presentation/providers/reader_providers.dart';
import 'package:mekuru/features/reader/presentation/providers/user_font_providers.dart';
import 'package:mekuru/features/settings/data/models/home_tab_layout.dart';
import 'package:mekuru/features/settings/data/models/setting_id.dart';
import 'package:mekuru/features/settings/presentation/providers/app_settings_providers.dart';
import 'package:mekuru/features/settings/presentation/screens/settings_screen.dart';
import 'package:mekuru/features/settings/presentation/widgets/home_tab_ui.dart';
import 'package:mekuru/features/settings/presentation/widgets/setting_anchor.dart';
import 'package:mekuru/features/settings/presentation/widgets/setting_ui.dart';
import 'package:mekuru/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../shared/fake_download_notifiers.dart';
import '../../shared/fake_user_font_store.dart';
import '../../shared/reader_settings_test_helpers.dart';
import '../../test_app.dart';

/// A user whose settings decide which rows there are. Titles are compared in
/// their language: two messages can be the same in one and differ in another.
class _User {
  const _User(
    this.name,
    this.platform, {
    this.language = 'en',
    this.pro = false,
    this.lowRamMode = false,
    this.reader = const ReaderSettings(),
  });

  final String name;
  final TargetPlatform platform;
  final String language;
  final bool pro;
  final bool lowRamMode;
  final ReaderSettings reader;
}

const _users = [
  _User('Android', TargetPlatform.android),
  _User(
    'Android in Japanese with Pro, sepia and JLPT furigana',
    TargetPlatform.android,
    language: 'ja',
    pro: true,
    reader: ReaderSettings(
      colorMode: ColorMode.sepia,
      furiganaMode: FuriganaMode.aboveLevel,
    ),
  ),
  _User('Android in Low RAM mode', TargetPlatform.android, lowRamMode: true),
  _User('iOS', TargetPlatform.iOS),
  _User(
    'iOS in Japanese with Pro and WaniKani furigana',
    TargetPlatform.iOS,
    language: 'ja',
    pro: true,
    reader: ReaderSettings(furiganaMode: FuriganaMode.wanikani),
  ),
];

/// The pages the search looks into: Settings itself (null) and every page
/// with a [SettingId] on it.
final _pages = {for (final id in SettingId.values) id.place.page};

/// The pages it finds only by the row that opens them. Their rows are the
/// user's own (dictionaries, an Anki note type, servers), or few and plain
/// from the page's name.
const _foundByTheirRow = {
  SettingsPage.dictionaries,
  SettingsPage.moreDictionaries,
  SettingsPage.anki,
  SettingsPage.wanikani,
  SettingsPage.bookServers,
  SettingsPage.navigationBar,
  SettingsPage.about,
};

/// Lets a page load. A row that waits shows a spinner, which never settles.
Future<void> _load(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

/// Shows [page] to [user], with the row of [highlight] scrolled to, and
/// answers which settings of the page have a row for them.
Future<List<SettingId>> _pumpPage(
  WidgetTester tester,
  _User user,
  SettingsPage? page, {
  SettingId? highlight,
}) async {
  mockWifiConnected(true);
  final navigator = GlobalKey<NavigatorState>();
  late List<SettingId> shown;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...fakeDownloadNotifierOverrides([]),
        proUnlockedProvider.overrideWith(
          () => FakeProUnlockedNotifier(user.pro),
        ),
        lowRamModeProvider.overrideWithBuild((_, _) => user.lowRamMode),
        readerSettingsProvider.overrideWithBuild((_, _) => user.reader),
        userFontStoreProvider.overrideWithValue(FakeUserFontStore()),
        localOcrSupportedProvider.overrideWith((_) async => true),
        backupHistoryProvider.overrideWith((_) async => []),
      ],
      child: buildLocalizedTestApp(
        navigatorKey: navigator,
        locale: Locale(user.language),
        home: Consumer(
          builder: (context, ref, _) {
            shown = [
              for (final id in SettingId.values)
                if (id.place.page == page && id.isShown(ref)) id,
            ];
            return page == null ? const SettingsScreen() : const SizedBox();
          },
        ),
      ),
    ),
  );
  await _load(tester);
  if (page != null) {
    navigator.currentState!.push(page.route(highlight: highlight));
    await _load(tester);
  }
  return shown;
}

/// Runs [body] on [platform].
Future<void> _on(TargetPlatform platform, Future<void> Function() body) async {
  debugDefaultTargetPlatformOverride = platform;
  try {
    await body();
  } finally {
    debugDefaultTargetPlatformOverride = null;
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    debugTranslationEngine = DownloadableStandardTranslation();
    debugGemmaModelOps = gemmaNotInstalled;
  });
  tearDown(() {
    debugTranslationEngine = null;
    debugGemmaModelOps = null;
  });

  test('every page is one the search looks into, or finds by its row', () {
    expect({..._pages, ..._foundByTheirRow}, {null, ...SettingsPage.values});
    expect(_pages.intersection(_foundByTheirRow), isEmpty);
    expect({
      for (final id in SettingId.values) id.opens,
    }, containsAll(SettingsPage.values));
  });

  test('the path of a page ends with the title of the row that opens it', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      for (final place in SettingsPlace.values) {
        if (place.page case final page?) {
          final row = SettingId.values.singleWhere((id) => id.opens == page);
          expect(place.path(l10n), endsWith(row.texts(l10n).title));
        }
      }
    }
  });

  for (final user in _users) {
    for (final page in _pages) {
      testWidgets(
        'the search knows every row of ${page?.name ?? 'Settings'}: '
        '${user.name}',
        (tester) => _on(user.platform, () async {
          useTallView(tester, height: 6000);
          final shown = await _pumpPage(tester, user, page);
          final l10n = lookupAppLocalizations(Locale(user.language));

          final anchors = [
            for (final anchor in tester.widgetList<SettingAnchor>(
              find.byType(SettingAnchor),
            ))
              anchor.id,
          ];
          expect(
            anchors,
            shown,
            reason: 'the ids that isShown(), once each and in their order',
          );
          for (final id in shown) {
            expect(
              find.descendant(
                of: find.byWidgetPredicate(
                  (widget) => widget is SettingAnchor && widget.id == id,
                ),
                matching: find.text(id.texts(l10n).title),
              ),
              findsWidgets,
              reason: "${id.name}: the search shows the row's own title",
            );
          }

          final forgotten = {
            for (final row
                in find
                    .byWidgetPredicate((w) => settingRowTitle(w) != null)
                    .evaluate())
              if (row.findAncestorWidgetOfExactType<SettingAnchor>() == null)
                settingRowTitle(row.widget)!,
          };
          // A hidden tab's page is no setting. The search finds Navigation
          // bar by the tab's name instead.
          if (page == null) {
            forgotten.removeAll([
              for (final tab in HomeTab.values) tab.pageTitle(l10n),
            ]);
          }
          expect(
            forgotten,
            isEmpty,
            reason:
                'Settings search can not find these rows. Give each a '
                'SettingId (lib/features/settings/data/models/setting_id.dart), '
                'its texts (setting_ui.dart), and a SettingAnchor around it.',
          );
        }),
      );
    }
  }

  for (final page in _pages.nonNulls) {
    testWidgets(
      'the last row of ${page.name} scrolls into view on a phone, tinted',
      (tester) => _on(TargetPlatform.android, () async {
        tester.view
          ..physicalSize = const Size(320, 640)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final last = SettingId.values.lastWhere((id) => id.place.page == page);
        await _pumpPage(tester, _users[1], page, highlight: last);

        final row = find.byWidgetPredicate(
          (widget) => widget is SettingAnchor && widget.id == last,
        );
        final bounds = tester.getRect(row);
        expect(bounds.top, greaterThanOrEqualTo(0));
        expect(bounds.top, lessThan(600));
        double tint() => tester
            .widget<ColoredBox>(
              find.descendant(of: row, matching: find.byType(ColoredBox)).first,
            )
            .color
            .a;
        expect(tint(), 1);

        await tester.pump(const Duration(seconds: 2));
        await tester.pump(const Duration(seconds: 1));
        expect(tint(), 0);
      }),
    );
  }
}
