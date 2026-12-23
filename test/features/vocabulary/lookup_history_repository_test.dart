import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/features/vocabulary/data/repositories/lookup_history_repository.dart';

import '../../shared/test_database.dart';

DictionaryEntry _entry(
  String expression,
  String reading, {
  String glossaries = '["to eat"]',
}) => DictionaryEntry(
  id: 1,
  expression: expression,
  reading: reading,
  entryKind: 'regular',
  kanjiOnyomi: '',
  kanjiKunyomi: '',
  definitionTags: '',
  rules: '',
  termTags: '',
  glossaries: glossaries,
  searchText: '',
  dictionaryId: 1,
);

void main() {
  late AppDatabase db;
  late LookupHistoryRepository history;

  setUp(() {
    db = createTestDatabase();
    history = LookupHistoryRepository(db);
  });
  tearDown(() => db.close());

  /// Looks [words] up in order, a day apart, so none share a time.
  Future<void> seed(Map<String, int> words) async {
    var day = 1;
    for (final MapEntry(key: word, value: count) in words.entries) {
      await db
          .into(db.lookedUpWords)
          .insert(
            LookedUpWordsCompanion.insert(
              expression: word,
              lookupCount: Value(count),
              lastLookedUpAt: Value(DateTime(2026, 12, day++)),
            ),
          );
    }
  }

  Future<List<String>> shown({
    String query = '',
    LookupHistorySort sort = LookupHistorySort.recent,
  }) async => [
    for (final word in await history.watch(query: query, sort: sort).first)
      word.expression,
  ];

  test('a word looked up again is one row, counted, with its latest '
      'sentence', () async {
    await history.record(
      _entry('食べる', 'たべる'),
      sentenceContext: 'パンを食べる。',
      source: 'epub',
    );
    await history.record(
      _entry('食べる', 'たべる'),
      sentenceContext: '魚を食べる。',
      source: 'epub',
    );
    // A lookup without a sentence keeps the one there is.
    await history.record(_entry('食べる', 'たべる'), source: 'manga');

    final word = (await history.watch().first).single;
    expect(word.lookupCount, 3);
    expect(word.reading, 'たべる');
    expect(word.definition, 'to eat');
    expect(word.sentenceContext, '魚を食べる。');
    expect(word.source, 'manga');
  });

  test('one spelling with two readings is two words', () async {
    await history.record(_entry('辛い', 'からい'));
    await history.record(_entry('辛い', 'つらい'));

    expect(await history.watch().first, hasLength(2));
  });

  test('the latest word comes first, or the most looked up', () async {
    await seed({'一': 5, '二': 1, '三': 5});

    expect(await shown(), ['三', '二', '一']);
    expect(await shown(sort: LookupHistorySort.mostLookedUp), ['三', '一', '二']);
  });

  test('a search reads the word, its reading, definition and sentence, and '
      'takes % as written', () async {
    await history.record(_entry('食べる', 'たべる'), sentenceContext: '100%食べる');
    await history.record(_entry('犬', 'いぬ', glossaries: '["Dog"]'));

    expect(await shown(query: ' たべ '), ['食べる']);
    expect(await shown(query: 'dog'), ['犬']);
    expect(await shown(query: 'DOG'), ['犬']);
    expect(await shown(query: '0%'), ['食べる']);
    expect(await shown(query: '%'), ['食べる']);
    expect(await shown(query: '猫'), isEmpty);
  });

  test('a deleted word can be brought back as it was', () async {
    await history.record(_entry('食べる', 'たべる'));
    await history.record(_entry('食べる', 'たべる'));
    final word = (await history.watch().first).single;

    await history.delete(word.id);
    expect(await history.watch().first, isEmpty);

    await history.restore(word);
    expect((await history.watch().first).single, word);

    // Looked up again before Undo: the new row stands.
    await history.delete(word.id);
    await history.record(_entry('食べる', 'たべる'));
    await history.restore(word);
    expect((await history.watch().first).single.lookupCount, 1);
  });

  test('clear empties the list and leaves saved words', () async {
    expect(await history.watchHasWords().first, isFalse);
    await seed({'一': 1, '二': 1});
    expect(await history.watchHasWords().first, isTrue);
    await db
        .into(db.savedWords)
        .insert(SavedWordsCompanion.insert(expression: '一', glossaries: '[]'));

    await history.clear();

    expect(await history.watch().first, isEmpty);
    expect(await db.select(db.savedWords).get(), hasLength(1));
  });

  test('a failed write is reported without the word, not thrown', () async {
    final logs = <String>[];
    usageLogSinkOverride = (message, attributes, {required isWarning}) =>
        logs.add('$message ${attributes.values.map((a) => a.value)}');
    usageAnalyticsSinkOverride = (_, _) {};
    usageIssueSinkOverride = (_, _) {};
    addTearDown(() {
      usageLogSinkOverride = null;
      usageAnalyticsSinkOverride = null;
      usageIssueSinkOverride = null;
    });
    await db.customStatement('DROP TABLE looked_up_words');

    await history.record(_entry('食べる', 'たべる'), sentenceContext: '魚を食べる。');

    expect(logs.single, startsWith('lookup.history_failed'));
    expect(logs.single, isNot(contains('食べる')));
  });
}
