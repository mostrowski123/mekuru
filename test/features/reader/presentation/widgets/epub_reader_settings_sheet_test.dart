import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/features/reader/data/models/reader_settings.dart';
import 'package:mekuru/features/reader/presentation/providers/reader_providers.dart';
import 'package:mekuru/features/reader/presentation/providers/user_font_providers.dart';
import 'package:mekuru/features/reader/presentation/widgets/reader_settings/epub_reader_settings_sheet.dart';
import 'package:mekuru/features/settings/presentation/providers/app_settings_providers.dart';
import 'package:mekuru/features/wanikani/presentation/providers/wanikani_providers.dart';
import 'package:mekuru/l10n/generated/app_localizations_en.dart';
import 'package:mekuru/shared/widgets/settings/settings_rows.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../shared/fake_user_font_store.dart';
import '../../../../shared/reader_settings_test_helpers.dart';
import '../../../../shared/wanikani_test_fakes.dart';
import '../../../../test_app.dart';

Future<ProviderContainer> _pumpSheet(
  WidgetTester tester, {
  String? bookLanguage = 'ja',
  void Function(String, Object)? onSettingChanged,
  FakeWanikaniStorage? wanikaniStorage,
}) async {
  final container = ProviderContainer(
    overrides: [
      readerBrightnessProvider.overrideWith(FakeReaderBrightnessNotifier.new),
      userFontStoreProvider.overrideWithValue(FakeUserFontStore()),
      if (wanikaniStorage != null)
        wanikaniStorageProvider.overrideWithValue(wanikaniStorage),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: buildLocalizedTestApp(
        home: Scaffold(
          body: EpubReaderSettingsSheet(
            bookLanguage: bookLanguage,
            onSettingChanged: onSettingChanged ?? (_, _) {},
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('renders the three section headers', (tester) async {
    await _pumpSheet(tester);
    expect(find.text('This book'), findsOneWidget);
    await scrollSettingsTo(tester, find.text('Display'));
    expect(find.text('Display'), findsOneWidget);
    await scrollSettingsTo(tester, find.text('Behavior'));
    expect(find.text('Behavior'), findsOneWidget);
  });

  testWidgets('furigana row shows the current mode, defaulting to Book', (
    tester,
  ) async {
    await _pumpSheet(tester);
    await scrollSettingsTo(tester, find.text('Furigana'));
    expect(find.text('Furigana'), findsOneWidget);
    expect(find.text('Book'), findsOneWidget);
    // The other modes live in the picker, not squeezed into the row.
    expect(find.text('All kanji'), findsNothing);
  });

  testWidgets('furigana picker lists every mode and applies the choice', (
    tester,
  ) async {
    final changes = <String>[];
    final container = await _pumpSheet(
      tester,
      onSettingChanged: (setting, value) => changes.add(setting),
    );
    await scrollSettingsTo(tester, find.text('Furigana'));
    await tester.tap(find.byKey(const Key('reader-furigana-mode')));
    await tester.pumpAndSettle();

    for (final label in ['Off', 'Book', 'All kanji', 'JLPT', 'WaniKani']) {
      expect(find.text(label), findsWidgets);
    }

    await tester.tap(find.text('All kanji'));
    await tester.pumpAndSettle();

    expect(
      container.read(readerSettingsProvider).furiganaMode,
      FuriganaMode.all,
    );
    expect(changes, contains('furigana_mode'));
    expect(find.text('All kanji'), findsOneWidget);
  });

  testWidgets('WaniKani mode without synced kanji offers to link', (
    tester,
  ) async {
    final container = await _pumpSheet(tester);
    await scrollSettingsTo(tester, find.text('Furigana'));
    expect(find.byKey(const Key('reader-wanikani-link-prompt')), findsNothing);

    container
        .read(readerSettingsProvider.notifier)
        .setFuriganaMode(FuriganaMode.wanikani);
    await tester.pumpAndSettle();

    await scrollSettingsTo(tester, find.text('Link your WaniKani account'));
    expect(
      find.byKey(const Key('reader-wanikani-link-prompt')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('reader-wanikani-stage')), findsNothing);
  });

  testWidgets('WaniKani mode with synced kanji reveals the stage picker', (
    tester,
  ) async {
    final changes = <String>[];
    final storage = FakeWanikaniStorage(
      token: 'tok',
      snapshot: snapshotAt(DateTime.utc(2026, 9, 10)),
    );
    final container = await _pumpSheet(
      tester,
      onSettingChanged: (setting, value) => changes.add(setting),
      wanikaniStorage: storage,
    );
    await container.read(wanikaniProvider.notifier).loadPersistedSettings();
    container
        .read(readerSettingsProvider.notifier)
        .setFuriganaMode(FuriganaMode.wanikani);
    await tester.pumpAndSettle();

    await scrollSettingsTo(tester, find.text('Hide furigana at'));
    expect(find.byKey(const Key('reader-wanikani-link-prompt')), findsNothing);
    expect(find.text('Burned'), findsOneWidget);

    await tester.tap(find.byKey(const Key('reader-wanikani-stage')));
    await tester.pumpAndSettle();
    expect(find.text('Hide furigana for kanji at'), findsOneWidget);
    await tester.tap(find.text('Guru and up'));
    await tester.pumpAndSettle();

    expect(container.read(readerSettingsProvider).furiganaWanikaniMinStage, 5);
    expect(changes, contains('furigana_wanikani_stage'));
    expect(find.text('Guru and up'), findsOneWidget);
  });

  testWidgets('JLPT mode reveals the level picker and sets the level', (
    tester,
  ) async {
    final changes = <String>[];
    final container = await _pumpSheet(
      tester,
      onSettingChanged: (setting, value) => changes.add(setting),
    );

    await scrollSettingsTo(tester, find.text('Furigana'));
    expect(find.text('Furigana for kanji above'), findsNothing);

    container
        .read(readerSettingsProvider.notifier)
        .setFuriganaMode(FuriganaMode.aboveLevel);
    await tester.pumpAndSettle();

    await scrollSettingsTo(tester, find.text('Furigana for kanji above'));
    await tester.tap(find.text('N2'));
    await tester.pumpAndSettle();

    expect(container.read(readerSettingsProvider).furiganaJlptLevel, 2);
    expect(changes, contains('furigana_jlpt_level'));
  });

  testWidgets('vertical text switch is disabled for non-CJK books', (
    tester,
  ) async {
    await _pumpSheet(tester, bookLanguage: 'en');
    final row = tester.widget<SettingsSwitchRow>(
      find.byType(SettingsSwitchRow).first,
    );
    expect(row.onChanged, isNull);
  });

  // A book's own formatting, the reader's choice, and the line shown under
  // the switch (null: none).
  final en = AppLocalizationsEn();
  for (final (label, ppd, verticalCss, verticalText, line) in [
    // Vertical text is the default for its right-to-left spine, but none of
    // the book's own styling is vertical.
    (
      'an rtl spine and no vertical CSS, vertical off',
      'rtl',
      false,
      false,
      null,
    ),
    ('an rtl spine and no vertical CSS, vertical on', 'rtl', false, true, null),
    (
      'vertical CSS, vertical off',
      null,
      true,
      false,
      en.readerHorizontalTextNonNativeWarning,
    ),
    (
      'an ltr spine and no vertical CSS, vertical on',
      'ltr',
      false,
      true,
      en.readerVerticalTextNonNativeWarning,
    ),
  ]) {
    testWidgets('the line under Vertical text is true to the book: $label', (
      tester,
    ) async {
      final container = await _pumpSheet(tester);
      container
          .read(readerSettingsProvider.notifier)
          .applyBookDefaults(
            bookId: 1,
            language: 'ja',
            pageProgressionDirection: ppd,
            hasVerticalCss: verticalCss,
            overrideVerticalText: verticalText,
          );
      await tester.pumpAndSettle();

      expect(container.read(readerSettingsProvider).verticalText, verticalText);
      expect(
        find.textContaining('originally formatted'),
        findsNWidgets(line == null ? 0 : 1),
      );
      if (line != null) expect(find.text(line), findsOneWidget);
    });
  }

  testWidgets('split vertical text is disabled when vertical text is off', (
    tester,
  ) async {
    final container = await _pumpSheet(tester);
    container.read(readerSettingsProvider.notifier).setVerticalText(false);
    await tester.pumpAndSettle();

    final splitFinder = find.widgetWithText(
      SettingsSwitchRow,
      'Split Vertical Text',
    );
    await scrollSettingsTo(tester, splitFinder);
    final splitRow = tester.widget<SettingsSwitchRow>(splitFinder);
    expect(splitRow.onChanged, isNull);
  });

  testWidgets('scroll view toggles the setting and disables split text', (
    tester,
  ) async {
    final changes = <String>[];
    final container = await _pumpSheet(
      tester,
      onSettingChanged: (setting, value) => changes.add(setting),
    );

    final scrollFinder = find.widgetWithText(SettingsSwitchRow, 'Scroll View');
    await scrollSettingsTo(tester, scrollFinder);
    await tester.tap(
      find.descendant(of: scrollFinder, matching: find.byType(Switch)),
    );
    await tester.pumpAndSettle();

    expect(container.read(readerSettingsProvider).scrollView, isTrue);
    expect(changes, contains('scroll_view'));
    final splitFinder = find.widgetWithText(
      SettingsSwitchRow,
      'Split Vertical Text',
    );
    await scrollSettingsTo(tester, splitFinder);
    expect(tester.widget<SettingsSwitchRow>(splitFinder).onChanged, isNull);
  });

  testWidgets('two pages on wide screens is off and toggles the setting', (
    tester,
  ) async {
    final changes = <String>[];
    final container = await _pumpSheet(
      tester,
      onSettingChanged: (setting, value) => changes.add(setting),
    );

    final row = find.widgetWithText(
      SettingsSwitchRow,
      'Two pages on wide screens',
    );
    await scrollSettingsTo(tester, row);
    expect(tester.widget<SettingsSwitchRow>(row).value, isFalse);
    await tester.tap(find.descendant(of: row, matching: find.byType(Switch)));
    await tester.pumpAndSettle();

    expect(container.read(readerSettingsProvider).epubTwoPage, isTrue);
    expect(changes, contains('epub_two_page'));

    // Scroll view has no pages to put side by side.
    container.read(readerSettingsProvider.notifier).setScrollView(true);
    await tester.pumpAndSettle();
    expect(tester.widget<SettingsSwitchRow>(row).onChanged, isNull);
  });

  group('small kana in furigana', () {
    final row = find.ancestor(
      of: find.textContaining('Small kana in furigana'),
      matching: find.byType(SettingsSwitchRow),
    );

    testWidgets('is off, and turns on for every book', (tester) async {
      final changes = <String>[];
      final container = await _pumpSheet(
        tester,
        onSettingChanged: (setting, value) => changes.add(setting),
      );
      await scrollSettingsTo(tester, row);
      expect(tester.widget<SettingsSwitchRow>(row).value, isFalse);

      await tester.tap(find.descendant(of: row, matching: find.byType(Switch)));
      await tester.pumpAndSettle();

      expect(container.read(readerSettingsProvider).smallKanaFurigana, isTrue);
      expect(changes, contains('small_kana_furigana'));
    });

    testWidgets('its info button says what it changes', (tester) async {
      await _pumpSheet(tester);
      await scrollSettingsTo(tester, row);

      await tester.tap(
        find.descendant(
          of: row,
          matching: find.byTooltip('What does this do?'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('older printing style'), findsOneWidget);
      expect(find.textContaining("book file isn't changed"), findsOneWidget);
    });

    testWidgets('is not offered while furigana is off', (tester) async {
      final container = await _pumpSheet(tester);
      await scrollSettingsTo(tester, row);
      expect(row, findsOneWidget);

      container
          .read(readerSettingsProvider.notifier)
          .setFuriganaMode(FuriganaMode.hide);
      await tester.pumpAndSettle();

      expect(row, findsNothing);
    });
  });

  testWidgets('changing font size reports telemetry with the setting name', (
    tester,
  ) async {
    final changes = <String>[];
    await _pumpSheet(
      tester,
      onSettingChanged: (setting, value) => changes.add(setting),
    );

    final fontSizeSlider = find.descendant(
      of: find.ancestor(
        of: find.text('Font Size'),
        matching: find.byType(SettingsSliderRow),
      ),
      matching: find.byType(Slider),
    );
    await scrollSettingsTo(tester, find.text('Font Size'));
    await tester.drag(fontSizeSlider, const Offset(60, 0));
    await tester.pumpAndSettle();
    expect(changes, contains('font_size'));
  });

  testWidgets('the Font row shows the choice and opens the picker', (
    tester,
  ) async {
    await _pumpSheet(tester);
    final row = find.byKey(const Key('reader-font'));
    await scrollSettingsTo(tester, row);
    expect(
      find.descendant(of: row, matching: find.text('Book default')),
      findsOneWidget,
    );
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.text('Add font…'), findsOneWidget);
  });

  testWidgets('display section labels the font and sizes the lookup text', (
    tester,
  ) async {
    final changes = <String>[];
    final container = await _pumpSheet(
      tester,
      onSettingChanged: (setting, value) => changes.add(setting),
    );

    await scrollSettingsTo(tester, find.text('Font'));
    expect(find.text('Font'), findsOneWidget);

    final lookupRow = find.ancestor(
      of: find.text('Lookup Font Size'),
      matching: find.byType(SettingsSliderRow),
    );
    await scrollSettingsTo(tester, lookupRow);
    final slider = find.descendant(
      of: lookupRow,
      matching: find.byType(Slider),
    );
    await tester.drag(slider, const Offset(60, 0));
    await tester.pumpAndSettle();

    expect(
      container.read(lookupFontSizeProvider),
      greaterThan(LookupFontSizeNotifier.defaultSize),
    );
    expect(changes, contains('lookup_font_size'));
  });
}
