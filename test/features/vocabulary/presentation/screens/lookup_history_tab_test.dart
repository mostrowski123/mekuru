import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/features/reader/presentation/widgets/lookup_sheet.dart';
import 'package:mekuru/features/vocabulary/data/repositories/lookup_history_repository.dart';
import 'package:mekuru/features/vocabulary/presentation/screens/vocabulary_screen.dart';
import 'package:mekuru/l10n/generated/app_localizations_en.dart';
import 'package:mekuru/main.dart' show databaseProvider;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../shared/test_database.dart';
import '../../../../test_app.dart';

final _en = AppLocalizationsEn();

void main() {
  late AppDatabase db;
  late LookupHistoryRepository history;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = createTestDatabase();
    history = LookupHistoryRepository(db);
    final dictionaryId = await db
        .into(db.dictionaryMetas)
        .insert(DictionaryMetasCompanion.insert(name: 'JMdict'));
    for (final (expression, reading, meaning) in [
      ('食べる', 'たべる', 'to eat'),
      ('犬', 'いぬ', 'dog'),
    ]) {
      await db
          .into(db.dictionaryEntries)
          .insert(
            DictionaryEntriesCompanion.insert(
              expression: expression,
              reading: Value(reading),
              glossaries: '["$meaning"]',
              dictionaryId: dictionaryId,
            ),
          );
    }
  });
  tearDown(() => db.close());

  Future<void> lookUp(String expression, {String sentence = ''}) async {
    final entry = await (db.select(
      db.dictionaryEntries,
    )..where((t) => t.expression.equals(expression))).getSingle();
    await history.record(entry, sentenceContext: sentence, source: 'manga');
  }

  Future<void> saveCat() => db
      .into(db.savedWords)
      .insert(
        SavedWordsCompanion.insert(expression: '猫', glossaries: '["cat"]'),
      );

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: buildLocalizedTestApp(home: const VocabularyScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Unmounts, so the lists' drift streams are closed before the test ends.
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> openHistory(WidgetTester tester) async {
    await tester.tap(find.text(_en.vocabularyTabLookedUp));
    await tester.pumpAndSettle();
  }

  List<String> rows(WidgetTester tester) => [
    for (final tile in tester.widgetList<ListTile>(find.byType(ListTile)))
      (tile.title! as Text).data!,
  ];

  testWidgets('with nothing saved, the words looked up show first', (
    tester,
  ) async {
    await lookUp('食べる');
    await lookUp('食べる');
    await pump(tester);

    expect(find.text('食べる'), findsOneWidget);
    expect(find.text('たべる - to eat'), findsOneWidget);
    expect(find.textContaining('Looked up 2 times'), findsOneWidget);

    // The user's own pick stands when another lookup arrives.
    await tester.tap(find.text(_en.vocabularyTabSaved));
    await tester.pumpAndSettle();
    await lookUp('犬');
    await tester.pumpAndSettle();
    expect(find.text(_en.vocabularyEmptyTitle), findsOneWidget);
    await close(tester);
  });

  testWidgets('with saved words, those show first', (tester) async {
    await saveCat();
    await lookUp('食べる');
    await pump(tester);

    expect(find.text('猫'), findsOneWidget);
    expect(find.byTooltip(_en.vocabularyExportCsvTooltip), findsOneWidget);

    await openHistory(tester);
    expect(rows(tester), ['食べる']);
    expect(find.byTooltip(_en.vocabularyExportCsvTooltip), findsNothing);
    await close(tester);
  });

  testWidgets('an empty history opens and closes again', (tester) async {
    // MEKURU-3M: leaving it threw, since no search field had been shown.
    await saveCat();
    await pump(tester);

    await openHistory(tester);
    expect(find.text(_en.vocabularyHistoryEmptyTitle), findsOneWidget);

    await tester.tap(find.text(_en.vocabularyTabSaved));
    await tester.pumpAndSettle();
    expect(find.text('猫'), findsOneWidget);
    await close(tester);
  });

  testWidgets('one tap saves the word with its sentence', (tester) async {
    await lookUp('食べる', sentence: '魚を食べる。');
    await pump(tester);

    await tester.tap(find.byTooltip(_en.dictionarySaveToVocabularyTooltip));
    await tester.pumpAndSettle();

    final saved = await db.select(db.savedWords).getSingle();
    expect(
      (saved.expression, saved.reading, saved.glossaries),
      ('食べる', 'たべる', '["to eat"]'),
    );
    expect(saved.sentenceContext, '魚を食べる。');
    // It counts as a word from the manga it was found in.
    expect((await db.select(db.wordEvents).getSingle()).source, 'manga');
    expect(find.text(_en.dictionarySavedWord(expression: '食べる')), findsOne);
    // Saved now, and still on the history.
    expect(find.byTooltip(_en.dictionaryAlreadyInVocabTooltip), findsOneWidget);
    await close(tester);
  });

  testWidgets('a word no dictionary has any more says so and saves nothing', (
    tester,
  ) async {
    await lookUp('食べる');
    await db.delete(db.dictionaryEntries).go();
    await pump(tester);

    await tester.tap(find.byTooltip(_en.dictionarySaveToVocabularyTooltip));
    await tester.pumpAndSettle();

    expect(find.text(_en.dictionaryNoResultsFound), findsOneWidget);
    expect(await db.select(db.savedWords).get(), isEmpty);
    await close(tester);
  });

  testWidgets('a row opens the word without counting another lookup', (
    tester,
  ) async {
    await lookUp('食べる', sentence: '魚を食べる。');
    await pump(tester);

    await tester.tap(find.text('食べる'));
    await tester.pumpAndSettle();

    final sheet = tester.widget<LookupSheet>(find.byType(LookupSheet));
    expect(sheet.sentenceContext, '魚を食べる。');
    expect((await db.select(db.lookedUpWords).getSingle()).lookupCount, 1);
    await close(tester);
  });

  testWidgets('sorts by how often, searches, and says when nothing matches', (
    tester,
  ) async {
    await lookUp('食べる');
    await lookUp('食べる');
    await lookUp('犬');
    await pump(tester);
    expect(rows(tester), ['犬', '食べる']);

    await tester.tap(find.byTooltip(_en.librarySortBy));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(
        CheckedPopupMenuItem<LookupHistorySort>,
        _en.vocabularySortMostLookedUp,
      ),
    );
    await tester.pumpAndSettle();
    expect(rows(tester), ['食べる', '犬']);

    await tester.enterText(find.byType(TextField), 'dog');
    await tester.pumpAndSettle();
    expect(rows(tester), ['犬']);

    await tester.enterText(find.byType(TextField), '猫');
    await tester.pumpAndSettle();
    expect(find.text(_en.vocabularyNoMatches(query: '猫')), findsOneWidget);
    await tester.tap(find.text(_en.commonClearSearch));
    await tester.pumpAndSettle();
    expect(rows(tester), ['食べる', '犬']);
    await close(tester);
  });

  testWidgets('a swipe deletes a word and Undo brings it back', (tester) async {
    await lookUp('食べる');
    await lookUp('犬');
    await pump(tester);

    await tester.fling(find.text('犬'), const Offset(-500, 0), 1500);
    await tester.pumpAndSettle();
    expect(rows(tester), ['食べる']);

    await tester.tap(find.text(_en.commonUndo));
    await tester.pumpAndSettle();
    expect(rows(tester), ['犬', '食べる']);
    await close(tester);
  });

  testWidgets('Clear asks first, then empties the list', (tester) async {
    await lookUp('食べる');
    await pump(tester);

    await tester.tap(find.byTooltip(_en.vocabularyClearHistory));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_en.commonCancel));
    await tester.pumpAndSettle();
    expect(rows(tester), ['食べる']);

    await tester.tap(find.byTooltip(_en.vocabularyClearHistory));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_en.commonClear));
    await tester.pumpAndSettle();
    expect(find.text(_en.vocabularyHistoryEmptyTitle), findsOneWidget);
    expect(find.byTooltip(_en.vocabularyClearHistory), findsNothing);
    await close(tester);
  });
}
