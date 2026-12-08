import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mekuru/features/dictionary/presentation/screens/dictionary_search_screen.dart';
import 'package:mekuru/features/dictionary/presentation/widgets/kanji_strip.dart';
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

  Finder inStrip(String kanji) =>
      find.descendant(of: find.byType(KanjiStrip), matching: find.text(kanji));

  /// Taps [radical] in the radical chart, dragging the chart up to it.
  Future<void> pickRadical(WidgetTester tester, String radical) async {
    final target = find.descendant(
      of: find.byType(RadicalPicker),
      matching: find.text(radical),
    );
    await tester.dragUntilVisible(
      target,
      find.byType(RadicalPicker),
      const Offset(0, -150),
    );
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pump();
  }

  String searchText(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField).first).controller!.text;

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
    await pumpUntilVisible(tester, find.text(l10n.radicalPickerHint));

    // 食 is a component of its own in RADKFILE.
    await pickRadical(tester, '食');
    await pumpUntilVisible(tester, inStrip('食'));
    await tester.tap(inStrip('食'));
    await tester.tap(find.text(l10n.commonDone));
    await tester.pumpAndSettle();

    expect(searchText(tester), '食');
  });

  testWidgets('in the lookup sheet a picked kanji is looked up on Done', (
    tester,
  ) async {
    final db = createTestDatabase();
    addTearDown(db.close);
    await seedDictionaries(db);
    final submitted = <String>[];
    await tester.pumpWidget(
      buildIntegrationTestApp(
        db: db,
        home: Scaffold(
          body: SizedBox.expand(
            child: LookupSheet(
              selectedText: '食べる',
              editable: true,
              onTermSubmitted: submitted.add,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('食べる').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(l10n.dictionarySearchByRadical));
    await pumpUntilVisible(tester, find.text(l10n.radicalPickerHint));
    await pickRadical(tester, '食');
    await pumpUntilVisible(tester, inStrip('食'));
    await tester.tap(inStrip('食'));
    await tester.tap(find.text(l10n.commonDone));
    await tester.pumpAndSettle();

    expect(submitted, ['食']);
  });
}
