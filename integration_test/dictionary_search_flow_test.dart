import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mekuru/features/dictionary/data/services/handwriting/handwriting_recognizer.dart';
import 'package:mekuru/features/dictionary/presentation/providers/handwriting_providers.dart';
import 'package:mekuru/features/dictionary/presentation/screens/dictionary_search_screen.dart';
import 'package:mekuru/features/dictionary/presentation/widgets/handwriting_pad.dart';
import 'package:mekuru/features/dictionary/presentation/widgets/radical_picker.dart';
import 'package:mekuru/features/reader/presentation/widgets/lookup_sheet.dart';
import 'package:mekuru/l10n/generated/app_localizations.dart';

import 'shared/test_infrastructure.dart';
import 'test_helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late AppLocalizations l10n;

  setUp(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  testWidgets('search finds results and displays them', (tester) async {
    final db = createTestDatabase();
    addTearDown(db.close);
    await seedDictionaries(db);

    await tester.pumpWidget(
      buildIntegrationTestApp(db: db, home: const DictionarySearchScreen()),
    );
    await tester.pumpAndSettle();

    // Enter a search term.
    final searchField = find.byType(TextField);
    await tester.enterText(searchField, '食べる');
    // Wait for the 300ms debounce + search execution.
    await tester.pump(const Duration(milliseconds: 400));
    // Wait for the dictionary source label to appear, confirming results loaded.
    await pumpUntilVisible(
      tester,
      find.text('JMdict'),
      timeout: const Duration(seconds: 10),
    );
    await tester.pumpAndSettle();

    // Verify dictionary source name appears in results.
    expect(find.text('JMdict'), findsWidgets);
  });

  testWidgets('a definition added after the results joins the word, first', (
    tester,
  ) async {
    final db = createTestDatabase();
    addTearDown(db.close);
    await seedDictionaries(db);

    await tester.pumpWidget(
      buildIntegrationTestApp(db: db, home: const DictionarySearchScreen()),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '食べる');
    await tester.pump(const Duration(milliseconds: 400));
    final addButton = find.text(l10n.userDefinitionAdd);
    await pumpUntilVisible(
      tester,
      addButton,
      timeout: const Duration(seconds: 10),
    );
    await tester.ensureVisible(addButton);
    await tester.pumpAndSettle();
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    // The reading comes from the dictionary's 食べる, so the definition
    // joins that word's card.
    expect(find.widgetWithText(TextField, 'たべる'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, l10n.userDefinitionDefinitionLabel),
      'my own meaning',
    );
    await tester.pump();
    await tester.tap(find.text(l10n.commonSave));
    await pumpUntilVisible(
      tester,
      find.text(l10n.userDictionaryName),
      timeout: const Duration(seconds: 10),
    );
    await tester.pumpAndSettle();

    final jmdictLabel = find.text('JMdict').first;
    expect(
      tester.getTopLeft(find.text(l10n.userDictionaryName)).dy,
      lessThan(tester.getTopLeft(jmdictLabel).dy),
    );
  });

  testWidgets('search with no matches shows empty state', (tester) async {
    final db = createTestDatabase();
    addTearDown(db.close);
    await seedDictionaries(db);

    await tester.pumpWidget(
      buildIntegrationTestApp(db: db, home: const DictionarySearchScreen()),
    );
    await tester.pumpAndSettle();

    // Enter a nonsense search term.
    final searchField = find.byType(TextField);
    await tester.enterText(searchField, 'xxxyyy');
    await tester.pump(const Duration(milliseconds: 400));
    await pumpUntilVisible(
      tester,
      find.text(l10n.dictionaryNoResultsFound),
      timeout: const Duration(seconds: 10),
    );

    expect(find.text(l10n.dictionaryNoResultsFound), findsOneWidget);
  });

  testWidgets('search history records and replays', (tester) async {
    final db = createTestDatabase();
    addTearDown(db.close);
    await seedDictionaries(db);

    await tester.pumpWidget(
      buildIntegrationTestApp(db: db, home: const DictionarySearchScreen()),
    );
    await tester.pumpAndSettle();

    // Search for a word so it gets recorded in history.
    final searchField = find.byType(TextField);
    await tester.enterText(searchField, '食べる');
    await tester.pump(const Duration(milliseconds: 400));
    await pumpUntilVisible(
      tester,
      find.text('JMdict'),
      timeout: const Duration(seconds: 10),
    );

    // Wait past the 1.5s typing-pause debounce so the term commits to history.
    await tester.pump(const Duration(milliseconds: 1500));

    // Clear the search field to reveal history.
    final clearButton = find.byIcon(Icons.clear);
    await tester.tap(clearButton);
    await tester.pumpAndSettle();

    // Verify the "Recent" section and the history entry.
    await pumpUntilVisible(
      tester,
      find.text(l10n.dictionaryRecent),
      timeout: const Duration(seconds: 5),
    );
    expect(find.text('食べる'), findsOneWidget);

    // Tap the history item to re-search.
    await tester.tap(find.text('食べる'));
    await tester.pump(const Duration(milliseconds: 400));
    await pumpUntilVisible(
      tester,
      find.text('JMdict'),
      timeout: const Duration(seconds: 10),
    );

    // Results should be visible again.
    expect(find.text('JMdict'), findsWidgets);
  });

  /// In an open radical chart, taps 食 (a component of its own in RADKFILE),
  /// dragging the chart up to it, then the kanji 食, then Done.
  Future<void> pickShokuByRadical(WidgetTester tester) async {
    await pumpUntilVisible(tester, find.text(l10n.radicalPickerHint));
    final part = find.descendant(
      of: find.byType(RadicalPicker),
      matching: find.text('食'),
    );
    await tester.dragUntilVisible(
      part,
      find.byType(RadicalPicker),
      const Offset(0, -150),
    );
    await tester.pumpAndSettle();
    await tester.tap(part);
    await tester.pump();
    await pumpUntilVisible(tester, inKanjiStrip('食'));
    await tester.tap(inKanjiStrip('食'));
    await tester.tap(find.text(l10n.commonDone));
    await tester.pumpAndSettle();
  }

  /// In an open draw pad, draws one stroke down its upper half (the lower
  /// half can be below the screen) in small steps, as a finger does, then
  /// taps what it was read as, then Done. On the sheet around the pad that
  /// drag would pull the sheet down, so the pad must not have moved.
  Future<void> drawAndPick(WidgetTester tester, String kanji) async {
    final pad = find.byKey(HandwritingPad.drawingAreaKey);
    await pumpUntilVisible(tester, pad);
    // On iOS the keyboard may still be going away, moving the sheet with it:
    // wait until the pad stays put.
    var before = tester.getRect(pad);
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      final now = tester.getRect(pad);
      if (now == before) break;
      before = now;
    }
    final gesture = await tester.startGesture(
      before.topCenter + Offset(0, before.height * 0.1),
    );
    for (var i = 1; i <= 10; i++) {
      await gesture.moveTo(
        before.topCenter + Offset(0, before.height * (0.1 + 0.04 * i)),
      );
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await pumpUntilVisible(tester, inKanjiStrip(kanji));
    expect(tester.getRect(pad), before);
    await tester.tap(inKanjiStrip(kanji));
    await tester.tap(find.text(l10n.commonDone));
    await tester.pumpAndSettle();
  }

  Widget lookupSheet(List<String> submitted) => Scaffold(
    body: SizedBox.expand(
      child: LookupSheet(
        selectedText: '食べる',
        editable: true,
        onTermSubmitted: submitted.add,
      ),
    ),
  );

  /// Opens the lookup sheet's word for editing, then [input]'s tooltip.
  Future<void> editWordAndOpen(WidgetTester tester, String input) async {
    await tester.tap(find.text('食べる').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(input));
    await tester.pump();
  }

  testWidgets('a kanji found by its radicals goes into the search', (
    tester,
  ) async {
    final db = createTestDatabase();
    addTearDown(db.close);
    await seedDictionaries(db);
    await tester.pumpWidget(
      buildIntegrationTestApp(db: db, home: const DictionarySearchScreen()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(l10n.dictionarySearchByRadical));
    await pickShokuByRadical(tester);

    expect(firstFieldText(tester), '食');
  });

  testWidgets('in the lookup sheet a picked kanji is looked up on Done', (
    tester,
  ) async {
    final db = createTestDatabase();
    addTearDown(db.close);
    await seedDictionaries(db);
    final submitted = <String>[];
    await tester.pumpWidget(
      buildIntegrationTestApp(db: db, home: lookupSheet(submitted)),
    );
    await tester.pumpAndSettle();

    await editWordAndOpen(tester, l10n.dictionarySearchByRadical);
    await pickShokuByRadical(tester);

    expect(submitted, ['食']);
  });

  testWidgets('a kanji drawn on the pad goes into the search', (tester) async {
    final db = createTestDatabase();
    addTearDown(db.close);
    await seedDictionaries(db);
    final recognizer = _StrokeCountRecognizer();
    await tester.pumpWidget(
      buildIntegrationTestApp(
        db: db,
        home: const DictionarySearchScreen(),
        extraOverrides: [
          handwritingRecognizerProvider.overrideWithValue(recognizer),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(l10n.dictionarySearchByHandwriting));
    await drawAndPick(tester, '一');

    expect(recognizer.asked, [1]);
    expect(firstFieldText(tester), '一');
  });

  testWidgets('in the lookup sheet a drawn kanji is looked up on Done', (
    tester,
  ) async {
    final db = createTestDatabase();
    addTearDown(db.close);
    await seedDictionaries(db);
    final recognizer = _StrokeCountRecognizer();
    final submitted = <String>[];
    await tester.pumpWidget(
      buildIntegrationTestApp(
        db: db,
        home: lookupSheet(submitted),
        extraOverrides: [
          handwritingRecognizerProvider.overrideWithValue(recognizer),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await editWordAndOpen(tester, l10n.dictionarySearchByHandwriting);
    await drawAndPick(tester, '一');

    expect(recognizer.asked, [1]);
    expect(submitted, ['一']);
  });
}

/// Reads a drawing as the kanji for its number of strokes (一, 二, 三), with
/// its model already on the device: the draw pad on a device without ML Kit,
/// which handwriting_model_test.dart runs.
class _StrokeCountRecognizer implements HandwritingRecognizer {
  final asked = <int>[];

  @override
  Future<bool> isInstalled() async => true;

  @override
  Future<void> download({required bool wifiOnly}) async {}

  @override
  Future<void> delete() async {}

  @override
  Future<List<String>> recognize(
    List<InkStroke> strokes, {
    required double width,
    required double height,
  }) async {
    asked.add(strokes.length);
    return [
      ['一', '二', '三'][strokes.length - 1],
    ];
  }
}
