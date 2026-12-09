import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/features/manga/presentation/providers/pro_access_provider.dart';
import 'package:mekuru/features/reader/data/models/reader_settings.dart';
import 'package:mekuru/features/reader/presentation/providers/reader_providers.dart';
import 'package:mekuru/features/settings/presentation/screens/reading_settings_screen.dart';
import 'package:mekuru/shared/widgets/settings/settings_rows.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../shared/reader_settings_test_helpers.dart';
import '../../../../test_app.dart';

Future<ProviderContainer> _pumpScreen(
  WidgetTester tester, {
  bool proUnlocked = false,
}) async {
  final container = ProviderContainer(
    overrides: [
      proUnlockedProvider.overrideWith(
        () => FakeProUnlockedNotifier(proUnlocked),
      ),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: buildLocalizedTestApp(home: const ReadingSettingsScreen()),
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
    await _pumpScreen(tester);
    expect(find.text('All books'), findsOneWidget);
    await scrollSettingsTo(tester, find.text('EPUB'));
    expect(find.text('EPUB'), findsOneWidget);
    await scrollSettingsTo(tester, find.text('Manga'));
    expect(find.text('Manga'), findsOneWidget);
  });

  testWidgets('font size slider writes through the shared provider', (
    tester,
  ) async {
    final container = await _pumpScreen(tester);
    final before = container.read(readerSettingsProvider).fontSize;

    await tester.drag(find.byType(Slider).first, const Offset(80, 0));
    await tester.pumpAndSettle();

    expect(container.read(readerSettingsProvider).fontSize, isNot(before));
  });

  testWidgets(
    "line and letter spacing start at the book's own and write through",
    (tester) async {
      final container = await _pumpScreen(tester);
      for (final (title, value) in [
        ('Line Spacing', (ReaderSettings s) => s.lineHeight),
        ('Letter Spacing', (ReaderSettings s) => s.letterSpacing),
      ]) {
        final row = find.widgetWithText(SettingsSliderRow, title);
        await scrollSettingsTo(tester, row);
        final book = find.descendant(of: row, matching: find.text('Book'));
        expect(book, findsOneWidget, reason: title);

        await tester.drag(
          find.descendant(of: row, matching: find.byType(Slider)),
          const Offset(120, 0),
        );
        await tester.pumpAndSettle();

        expect(
          value(container.read(readerSettingsProvider)),
          greaterThan(value(const ReaderSettings())),
          reason: title,
        );
        expect(book, findsNothing, reason: title);
      }
    },
  );

  testWidgets('scroll view writes through and disables split text', (
    tester,
  ) async {
    final container = await _pumpScreen(tester);
    final scrollFinder = find.widgetWithText(SettingsSwitchRow, 'Scroll View');
    await scrollSettingsTo(tester, scrollFinder);
    await tester.tap(
      find.descendant(of: scrollFinder, matching: find.byType(Switch)),
    );
    await tester.pumpAndSettle();

    expect(container.read(readerSettingsProvider).scrollView, isTrue);
    final splitFinder = find.widgetWithText(
      SettingsSwitchRow,
      'Split Vertical Text',
    );
    await scrollSettingsTo(tester, splitFinder);
    expect(tester.widget<SettingsSwitchRow>(splitFinder).onChanged, isNull);
  });

  testWidgets('two pages on wide screens is off and writes through', (
    tester,
  ) async {
    final container = await _pumpScreen(tester);
    final row = find.widgetWithText(
      SettingsSwitchRow,
      'Two pages on wide screens',
    );
    await scrollSettingsTo(tester, row);
    expect(tester.widget<SettingsSwitchRow>(row).value, isFalse);

    await tester.tap(find.descendant(of: row, matching: find.byType(Switch)));
    await tester.pumpAndSettle();

    expect(container.read(readerSettingsProvider).epubTwoPage, isTrue);
  });

  group('small kana in furigana', () {
    final row = find.widgetWithText(
      SettingsSwitchRow,
      'Small kana in furigana',
    );

    testWidgets('is off, and turns on for every book', (tester) async {
      final container = await _pumpScreen(tester);
      await scrollSettingsTo(tester, row);
      expect(tester.widget<SettingsSwitchRow>(row).value, isFalse);

      await tester.tap(find.descendant(of: row, matching: find.byType(Switch)));
      await tester.pumpAndSettle();

      expect(container.read(readerSettingsProvider).smallKanaFurigana, isTrue);
    });

    testWidgets('its info button says what it changes', (tester) async {
      await _pumpScreen(tester);
      await scrollSettingsTo(tester, row);

      await tester.tap(
        find.descendant(
          of: row,
          matching: find.byTooltip('What does this do?'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('full-size kana'), findsOneWidget);
      expect(find.textContaining("book file isn't changed"), findsOneWidget);
    });
  });

  testWidgets('the manga background row shows and sets the choice', (
    tester,
  ) async {
    final container = await _pumpScreen(tester);
    final row = find.widgetWithText(ListTile, 'Background');
    await scrollSettingsTo(tester, row);
    expect(
      find.descendant(of: row, matching: find.text('Black')),
      findsOneWidget,
    );

    await tester.tap(row);
    await tester.pumpAndSettle();
    await tester.tap(find.text('White'));
    await tester.pumpAndSettle();

    expect(
      container.read(readerSettingsProvider).mangaBackground,
      MangaBackground.white,
    );
    expect(
      find.descendant(of: row, matching: find.text('White')),
      findsOneWidget,
    );
  });

  testWidgets('spread detection writes through', (tester) async {
    final container = await _pumpScreen(tester);
    final row = find.widgetWithText(
      SettingsSwitchRow,
      'Detect two-page spreads',
    );
    await scrollSettingsTo(tester, row);
    await tester.tap(find.descendant(of: row, matching: find.byType(Switch)));
    await tester.pumpAndSettle();

    expect(container.read(readerSettingsProvider).mangaDetectSpreads, isFalse);
  });

  testWidgets('volume buttons choice writes through on Android', (
    tester,
  ) async {
    final container = await _pumpScreen(tester);
    expect(
      container.read(readerSettingsProvider).volumeKeyPageTurn,
      VolumeKeyPageTurn.downNext,
    );

    await tester.tap(find.text('Off'));
    await tester.pumpAndSettle();

    expect(
      container.read(readerSettingsProvider).volumeKeyPageTurn,
      VolumeKeyPageTurn.off,
    );
  });

  testWidgets('volume buttons choice is hidden on iOS', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await _pumpScreen(tester);
    expect(find.text('Volume buttons turn pages'), findsNothing);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('Pro manga tiles are hidden without Pro', (tester) async {
    await _pumpScreen(tester);
    await scrollSettingsTo(tester, find.text('Manga'));
    // Scroll to the very bottom to be sure the Pro tiles would have built.
    await tester.drag(
      find.byType(Scrollable).first,
      const Offset(0, -1200),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    expect(find.text('White Threshold'), findsNothing);
    expect(find.text('Custom OCR Server'), findsNothing);
  });
}
