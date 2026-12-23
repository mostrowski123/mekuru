import 'package:drift/drift.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/features/dictionary/data/services/glossary_parser.dart';

/// How the history is ordered.
enum LookupHistorySort { recent, mostLookedUp }

/// The words looked up while reading, and how often.
class LookupHistoryRepository {
  LookupHistoryRepository(this._db);

  final AppDatabase _db;

  /// Rows the list shows at most. A search looks through all of them.
  static const maxShown = 500;

  /// Characters of a definition kept for the list's one-line preview.
  static const _previewLength = 200;

  /// Counts one lookup of [entry]'s word in [source] ('epub' or 'manga').
  /// Never throws: the callers show the lookup itself, which a full disk must
  /// not take away.
  Future<void> record(
    DictionaryEntry entry, {
    String sentenceContext = '',
    String source = 'other',
  }) async {
    try {
      final definition = GlossaryParser.oneLine(
        GlossaryParser.parse(entry.glossaries).firstOrNull ?? '',
      );
      final table = _db.lookedUpWords;
      await _db
          .into(table)
          .insert(
            LookedUpWordsCompanion.insert(
              expression: entry.expression,
              reading: Value(entry.reading),
              definition: Value(
                String.fromCharCodes(definition.runes.take(_previewLength)),
              ),
              sentenceContext: Value(sentenceContext),
              source: Value(source),
              lastLookedUpAt: Value(DateTime.now()),
            ),
            onConflict: DoUpdate.withExcluded(
              (old, excluded) => LookedUpWordsCompanion.custom(
                definition: excluded.definition,
                sentenceContext: sentenceContext.isEmpty
                    ? null
                    : excluded.sentenceContext,
                source: excluded.source,
                lookupCount: old.lookupCount + const Constant(1),
                lastLookedUpAt: excluded.lastLookedUpAt,
              ),
              target: [table.expression, table.reading],
            ),
          );
    } catch (e, st) {
      logFailure('lookup.history_failed', e, stackTrace: st);
    }
  }

  /// The words whose expression, reading, definition or sentence holds
  /// [query], at most [maxShown] of them.
  Stream<List<LookedUpWord>> watch({
    String query = '',
    LookupHistorySort sort = LookupHistorySort.recent,
  }) {
    final select = _db.select(_db.lookedUpWords)
      ..orderBy([
        if (sort == LookupHistorySort.mostLookedUp)
          (t) => OrderingTerm.desc(t.lookupCount),
        (t) => OrderingTerm.desc(t.lastLookedUpAt),
      ])
      ..limit(maxShown);
    final text = query.trim().toLowerCase();
    if (text.isNotEmpty) {
      select.where(
        (t) => Expression.or([
          for (final column in [
            t.expression,
            t.reading,
            t.definition,
            t.sentenceContext,
          ])
            // Not LIKE, which gives % and _ in the query a meaning.
            FunctionCallExpression<int>('instr', [
              column.lower(),
              Variable(text),
            ]).isBiggerThanValue(0),
        ]),
      );
    }
    return select.watch();
  }

  /// Whether any word was looked up.
  Stream<bool> watchHasWords() {
    final exists = existsQuery(_db.select(_db.lookedUpWords));
    return (_db.selectExpressions([
      exists,
    ])).watchSingle().map((row) => row.read(exists)!);
  }

  Future<void> delete(int id) =>
      (_db.delete(_db.lookedUpWords)..where((t) => t.id.equals(id))).go();

  /// Undoes [delete], unless the word was looked up again since.
  Future<void> restore(LookedUpWord word) =>
      _db.into(_db.lookedUpWords).insert(word, mode: InsertMode.insertOrIgnore);

  Future<void> clear() => _db.delete(_db.lookedUpWords).go();
}
