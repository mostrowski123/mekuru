import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/features/manga/presentation/providers/manga_reader_providers.dart';
import 'package:mekuru/features/manga/presentation/providers/pro_access_provider.dart';
import 'package:mekuru/features/reader/data/models/reader_settings.dart';
import 'package:mekuru/features/reader/presentation/providers/reader_providers.dart';
import 'package:mekuru/features/reader/presentation/providers/user_font_providers.dart';
import 'package:mekuru/features/settings/presentation/providers/app_settings_providers.dart';
import 'package:mekuru/features/settings/presentation/screens/both_readers_settings_screen.dart';
import 'package:mekuru/features/settings/presentation/screens/epub_settings_screen.dart';
import 'package:mekuru/features/settings/presentation/screens/lookup_settings_screen.dart';
import 'package:mekuru/features/settings/presentation/screens/manga_settings_screen.dart';
import 'package:mekuru/features/settings/presentation/screens/reading_settings_screen.dart';
import 'package:mekuru/shared/widgets/settings/settings_rows.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../shared/fake_user_font_store.dart';
import '../../../../shared/reader_settings_test_helpers.dart';
import '../../../../test_app.dart';

Future<ProviderContainer> _pumpScreen(
  WidgetTester tester,
  Widget screen, {
  bool proUnlocked = false,
}) async {
  final container = ProviderContainer(
    overrides: [
      proUnlockedProvider.overrideWith(
        () => FakeProUnlockedNotifier(proUnlocked),
      ),
      userFontStoreProvider.overrideWithValue(FakeUserFontStore()),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: buildLocalizedTestApp(home: screen),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  for (final (row, page) in [
    ('EPUB', EpubSettingsScreen),
    ('Manga', MangaSettingsScreen),
    ('Dictionary Popup', LookupSettingsScreen),
    ('Both Readers', BothReadersSettingsScreen),
  ]) {
    testWidgets('$row opens its page', (tester) async {
      await _pumpScreen(tester, const ReadingSettingsScreen());
      await tester.tap(find.text(row));
      await tester.pumpAndSettle();
      expect(find.byType(page), findsOneWidget);
    });
  }

  testWidgets('Both Readers names the volume buttons only on Android', (
    tester,
  ) async {
    await _pumpScreen(tester, const ReadingSettingsScreen());
    expect(find.textContaining('volume buttons'), findsOneWidget);

    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await _pumpScreen(tester, const ReadingSettingsScreen());
    expect(find.textContaining('volume buttons'), findsNothing);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('font size slider writes through the shared provider', (
    tester,
  ) async {
    final container = await _pumpScreen(tester, const EpubSettingsScreen());
    final before = container.read(readerSettingsProvider).fontSize;

    await tester.drag(find.byType(Slider).first, const Offset(80, 0));
    await tester.pumpAndSettle();

    expect(container.read(readerSettingsProvider).fontSize, isNot(before));
  });

  testWidgets(
    "line and letter spacing start at the book's own and write through",
    (tester) async {
      final container = await _pumpScreen(tester, const EpubSettingsScreen());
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

  testWidgets('the margin rows show their value apart from their name', (
    tester,
  ) async {
    await _pumpScreen(tester, const EpubSettingsScreen());
    for (final title in ['Horizontal Margin', 'Vertical Margin']) {
      final row = find.widgetWithText(SettingsSliderRow, title);
      await scrollSettingsTo(tester, row);
      expect(
        find.descendant(of: row, matching: find.textContaining(' px')),
        findsOneWidget,
        reason: title,
      );
    }
  });

  testWidgets('Sepia Intensity is there only in the sepia color mode', (
    tester,
  ) async {
    useTallView(tester);
    final container = await _pumpScreen(tester, const EpubSettingsScreen());
    expect(find.text('Sepia Intensity'), findsNothing);

    container
        .read(readerSettingsProvider.notifier)
        .setColorMode(ColorMode.sepia);
    await tester.pumpAndSettle();
    expect(find.text('Sepia Intensity'), findsOneWidget);
  });

  testWidgets('scroll view writes through and disables split text', (
    tester,
  ) async {
    final container = await _pumpScreen(tester, const EpubSettingsScreen());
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
    final container = await _pumpScreen(tester, const EpubSettingsScreen());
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
      final container = await _pumpScreen(tester, const EpubSettingsScreen());
      await scrollSettingsTo(tester, row);
      expect(tester.widget<SettingsSwitchRow>(row).value, isFalse);

      await tester.tap(find.descendant(of: row, matching: find.byType(Switch)));
      await tester.pumpAndSettle();

      expect(container.read(readerSettingsProvider).smallKanaFurigana, isTrue);
    });

    testWidgets('its info button says what it changes', (tester) async {
      await _pumpScreen(tester, const EpubSettingsScreen());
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
    final container = await _pumpScreen(tester, const MangaSettingsScreen());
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
    final container = await _pumpScreen(tester, const MangaSettingsScreen());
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
    final container = await _pumpScreen(
      tester,
      const BothReadersSettingsScreen(),
    );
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
    await _pumpScreen(tester, const BothReadersSettingsScreen());
    expect(find.text('Volume buttons turn pages'), findsNothing);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('the Font row shows the choice and opens the picker', (
    tester,
  ) async {
    await _pumpScreen(tester, const EpubSettingsScreen());
    final row = find.widgetWithText(ListTile, 'Font');
    expect(
      find.descendant(of: row, matching: find.text('Book default')),
      findsOneWidget,
    );
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.text('Add font…'), findsOneWidget);
  });

  testWidgets('furigana is on the EPUB page, for every book', (tester) async {
    final container = await _pumpScreen(tester, const EpubSettingsScreen());
    final row = find.byKey(const Key('reader-furigana-mode'));
    await scrollSettingsTo(tester, row);
    await tester.tap(row);
    await tester.pumpAndSettle();
    await tester.tap(find.text('JLPT'));
    await tester.pumpAndSettle();

    expect(
      container.read(readerSettingsProvider).furiganaMode,
      FuriganaMode.aboveLevel,
    );
    expect(find.text('Furigana for kanji above'), findsOneWidget);
  });

  testWidgets('the debug word overlay switches on the manga page', (
    tester,
  ) async {
    final container = await _pumpScreen(tester, const MangaSettingsScreen());
    final row = find.widgetWithText(SettingsSwitchRow, 'Debug Word Overlay');
    await scrollSettingsTo(tester, row);
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(container.read(mangaDebugWordOverlayProvider), isTrue);
  });

  testWidgets('the manga page sets the view mode and direction of manga '
      'without their own', (tester) async {
    final container = await _pumpScreen(tester, const MangaSettingsScreen());
    expect(find.textContaining('keeps its own choice'), findsOneWidget);

    await tester.tap(find.text('Scroll'));
    await tester.tap(find.text('Left to Right'));
    await tester.pumpAndSettle();

    final settings = container.read(readerSettingsProvider);
    expect(settings.mangaViewMode, MangaViewMode.scroll);
    expect(settings.mangaReadingDirection, ReaderDirection.ltr);
  });

  testWidgets('the dictionary popup page sets its text size and transparency', (
    tester,
  ) async {
    final container = await _pumpScreen(tester, const LookupSettingsScreen());
    await tester.drag(find.byType(Slider), const Offset(80, 0));
    await tester.tap(find.text('Transparent Lookup'));
    await tester.pumpAndSettle();

    expect(
      container.read(lookupFontSizeProvider),
      greaterThan(LookupFontSizeNotifier.defaultSize),
    );
    expect(
      container.read(readerSettingsProvider).mangaTransparentLookup,
      isFalse,
    );
  });

  for (final pro in [true, false]) {
    testWidgets(
      'the Pro manga rows are ${pro ? 'shown with' : 'hidden without'}'
      ' Pro',
      (tester) async {
        useTallView(tester);
        await _pumpScreen(
          tester,
          const MangaSettingsScreen(),
          proUnlocked: pro,
        );
        expect(find.text('Debug Word Overlay'), findsOneWidget);
        for (final title in ['White Threshold', 'Custom OCR Server']) {
          expect(find.text(title), pro ? findsOneWidget : findsNothing);
        }
      },
    );
  }
}
