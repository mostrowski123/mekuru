import 'package:drift/drift.dart';

/// Frequencies table — word frequency rank data from Yomitan dictionaries.
///
/// Stores the frequency rank for each expression/reading pair.
/// Lower rank = more common word (rank 1 is the most frequent).
// The first two hold every column the search for half-typed words reads, so it
// finds the most common of thousands of words without visiting their rows. The
// third is the few thousand very common words
// (DictionaryEntryWithSource.veryCommonRank) out of half a million rows.
@TableIndex(
  name: 'idx_freq_expr_rank',
  columns: {#expression, #reading, #frequencyRank, #dictionaryId},
)
@TableIndex(
  name: 'idx_freq_read_rank',
  columns: {#reading, #frequencyRank, #dictionaryId},
)
@TableIndex.sql(
  'CREATE INDEX idx_freq_very_common ON frequencies '
  '(expression, reading, frequency_rank, dictionary_id) '
  'WHERE frequency_rank <= 5000',
)
class Frequencies extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get expression => text()();
  TextColumn get reading => text().withDefault(const Constant(''))();
  IntColumn get frequencyRank => integer()();
  IntColumn get dictionaryId => integer()();
}
