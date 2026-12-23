import 'package:drift/drift.dart';

/// The words the user looked up while reading, one row per word, for the
/// Vocabulary tab's history. Kept on the device: never sent anywhere.
@TableIndex(name: 'idx_looked_up_recent', columns: {#lastLookedUpAt})
class LookedUpWords extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get expression => text()();
  TextColumn get reading => text().withDefault(const Constant(''))();

  /// The first definition on one line, cut to a preview. Saving the word and
  /// opening it read the dictionaries again.
  TextColumn get definition => text().withDefault(const Constant(''))();

  /// The sentence of the latest lookup that had one.
  TextColumn get sentenceContext => text().withDefault(const Constant(''))();

  /// Where the latest lookup was: 'epub' or 'manga', as WordEvents.source.
  TextColumn get source => text().withDefault(const Constant('other'))();
  IntColumn get lookupCount => integer().withDefault(const Constant(1))();
  DateTimeColumn get lastLookedUpAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
    {expression, reading},
  ];
}
