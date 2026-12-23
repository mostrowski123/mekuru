import 'dart:collection';
import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/core/utils/japanese_text.dart';
import 'package:mekuru/features/dictionary/data/models/dictionary_catalog.dart';
import 'package:mekuru/features/dictionary/data/services/english_gloss.dart';
import 'package:mekuru/features/dictionary/data/services/prefix_query_bounds.dart';
import 'package:mekuru/features/dictionary/data/services/sentence_words.dart';
import 'package:mekuru/features/dictionary/data/services/typed_search.dart';
import 'package:mekuru/features/reader/data/services/deinflection.dart';

/// When true, word lookup and compound resolution use the batched query path
/// that collapses per-candidate and per-tier round-trips into a single SQL
/// query each. When false, the original per-candidate/per-tier path runs.
/// Kept mutable (not `const`) so the A/B benchmark harness can flip it at
/// runtime. Must not change results or ordering — enforced by a differential
/// test.
bool kUseBatchedDictionaryLookup = true;

/// A dictionary entry paired with the name of the dictionary it came from.
class DictionaryEntryWithSource {
  static const int missingFrequencySortRank = 1 << 62;

  /// Words up to this rank are the ones a learner meets every day. They are
  /// tagged as very common, and an English search looks for them first.
  static const int veryCommonRank = 5000;

  /// Words up to this rank are tagged as common.
  static const int commonRank = 15000;

  final DictionaryEntry entry;
  final String dictionaryName;
  final int? frequencyRank;

  const DictionaryEntryWithSource({
    required this.entry,
    required this.dictionaryName,
    this.frequencyRank,
  });

  /// Convert a nullable frequency into a sortable rank where missing
  /// frequencies are treated as the least frequent.
  static int sortFrequencyRank(int? rank) {
    return rank ?? missingFrequencySortRank;
  }
}

/// A pitch accent result with its source dictionary name.
class PitchAccentResult {
  final String reading;
  final int downstepPosition;
  final String dictionaryName;
  final int dictionaryId;

  const PitchAccentResult({
    required this.reading,
    required this.downstepPosition,
    required this.dictionaryName,
    required this.dictionaryId,
  });
}

/// A value the first caller loads and later ones share. A failed load is not
/// kept.
class _Once<T> {
  Future<T>? _value;

  Future<T> call(Future<T> Function() load) => _value ??= _load(load);

  Future<T> _load(Future<T> Function() load) async {
    try {
      return await load();
    } catch (_) {
      _value = null;
      rethrow;
    }
  }
}

/// Cached dictionary metadata for avoiding repeated JOIN queries.
class _MetasCache {
  final Set<int> enabledIds;
  final Map<int, String> names;
  final Map<int, int> sortOrders;

  // They live here so that dropping the cache drops them too.
  final classTaggedIds = _Once<Set<int>>();
  final commonEntries = _Once<Map<int, int>>();

  _MetasCache({
    required this.enabledIds,
    required this.names,
    required this.sortOrders,
  });

  /// [enabledIds] for an SQL `IN (…)`.
  late final String enabledIdList = enabledIds.join(', ');

  /// [enabledIds] by their place in the user's list.
  late final List<int> idsInOrder = enabledIds.toList()
    ..sort((a, b) {
      final cmp = compare(a, b);
      return cmp != 0 ? cmp : a.compareTo(b);
    });

  /// SQL that sorts frequency rows the way ranks are picked: the list highest
  /// in the user's order first, then by rank. Ranks of two lists do not
  /// compare: one counts to 200,000, another grades words from 1 to 5.
  late final String frequencyOrder =
      '(CASE dictionary_id '
      '${[for (final (place, id) in idsInOrder.indexed) 'WHEN $id THEN $place'].join(' ')} '
      'END * 1000000000 + frequency_rank)';

  /// Dictionary [a] against dictionary [b] by their place in the user's
  /// list, 0 when they share it. Callers break the tie themselves.
  int compare(int a, int b) =>
      (sortOrders[a] ?? 0).compareTo(sortOrders[b] ?? 0);
}

/// Service for querying dictionary entries.
class DictionaryQueryService {
  final AppDatabase _db;
  var _metas = _Once<_MetasCache>();

  /// Finds the words of a sentence for [fuzzySearchWithSource]. Without it a
  /// sentence is not split.
  final SentenceTokenizer? _tokenize;

  DictionaryQueryService(this._db, {SentenceTokenizer? tokenize})
    : _tokenize = tokenize;

  /// Invalidate the cached dictionary metadata. Call this when dictionaries
  /// are toggled, reordered, deleted, or imported.
  void invalidateMetasCache() {
    _metas = _Once();
  }

  /// Ensure the dictionary metadata cache is populated.
  Future<_MetasCache> _ensureMetasCached() => _metas(_loadMetas);

  Future<_MetasCache> _loadMetas() async {
    final rows = await (_db.select(
      _db.dictionaryMetas,
    )..where((t) => t.isEnabled.equals(true))).get();

    final enabledIds = <int>{};
    final names = <int, String>{};
    final sortOrders = <int, int>{};

    for (final row in rows) {
      enabledIds.add(row.id);
      // Shown on results and sent to Anki; KANJIDIC detection relies only
      // on the name's start, which display names keep.
      names[row.id] = dictionaryDisplayName(row.name);
      sortOrders[row.id] = row.sortOrder;
    }

    return _MetasCache(
      enabledIds: enabledIds,
      names: names,
      sortOrders: sortOrders,
    );
  }

  /// Sort entries by their dictionary's sort order using the cached metadata.
  /// Ties within the same dictionary are broken by entry.id ascending so the
  /// result is deterministic regardless of the SQL row order or the
  /// underlying Dart sort algorithm's stability.
  void _sortBySortOrder(List<DictionaryEntry> entries, _MetasCache cache) {
    if (entries.length < 2) return;
    entries.sort((a, b) {
      final cmp = cache.compare(a.dictionaryId, b.dictionaryId);
      if (cmp != 0) return cmp;
      return a.id.compareTo(b.id);
    });
  }

  int _exactMatchPriority(WordKey word, Set<String> exactTerms) {
    final (expression, reading) = word;
    if (exactTerms.contains(expression)) return 0;
    if (exactTerms.contains(reading)) return 1;
    return 2;
  }

  void _sortExactMatches(
    List<DictionaryEntry> entries,
    _MetasCache cache,
    Set<String> exactTerms,
  ) {
    if (entries.length < 2 || exactTerms.isEmpty) {
      _sortBySortOrder(entries, cache);
      return;
    }

    entries.sort((a, b) {
      final priorityA = _exactMatchPriority(wordOf(a), exactTerms);
      final priorityB = _exactMatchPriority(wordOf(b), exactTerms);
      if (priorityA != priorityB) {
        return priorityA.compareTo(priorityB);
      }

      final cmp = cache.compare(a.dictionaryId, b.dictionaryId);
      if (cmp != 0) return cmp;
      return a.id.compareTo(b.id);
    });
  }

  /// The [rows] of a word with its frequency [rank] and the names of their
  /// dictionaries, in the user's dictionary order.
  List<DictionaryEntryWithSource> _withSource(
    List<DictionaryEntry> rows,
    int? rank,
    _MetasCache cache,
  ) {
    _sortBySortOrder(rows, cache);
    return [
      for (final entry in rows)
        DictionaryEntryWithSource(
          entry: entry,
          dictionaryName: cache.names[entry.dictionaryId] ?? '',
          frequencyRank: rank,
        ),
    ];
  }

  /// Every row spelled or read as one of [terms].
  Future<List<DictionaryEntry>> _entriesMatching(
    Iterable<String> terms,
    _MetasCache cache,
  ) => _entriesWhere(
    (t) => t.expression.isIn(terms) | t.reading.isIn(terms),
    cache,
  );

  /// Every row of [words], and of words that share their spelling.
  Future<List<DictionaryEntry>> _entriesSpelled(
    Iterable<WordKey> words,
    _MetasCache cache,
  ) async {
    if (words.isEmpty) return const [];
    final expressions = {for (final (expression, _) in words) expression};
    return _entriesWhere((t) => t.expression.isIn(expressions), cache);
  }

  Future<List<DictionaryEntry>> _entriesWhere(
    Expression<bool> Function($DictionaryEntriesTable t) matches,
    _MetasCache cache,
  ) {
    final query = _db.select(_db.dictionaryEntries)
      ..where((t) => matches(t) & t.dictionaryId.isIn(cache.enabledIds))
      ..orderBy([(t) => OrderingTerm.asc(t.id)]);
    return query.get();
  }

  /// Search entries by exact expression match.
  /// Only returns results from enabled dictionaries, ordered by dictionary sort order.
  Future<List<DictionaryEntry>> searchByExpression(String expression) async {
    final cache = await _ensureMetasCached();
    if (cache.enabledIds.isEmpty) return [];

    final results = await _entriesWhere(
      (t) => t.expression.equals(expression),
      cache,
    );
    _sortBySortOrder(results, cache);
    return results;
  }

  /// Search entries by reading (hiragana/katakana).
  /// Only returns results from enabled dictionaries, ordered by dictionary sort order.
  Future<List<DictionaryEntry>> searchByReading(String reading) async {
    final cache = await _ensureMetasCached();
    if (cache.enabledIds.isEmpty) return [];

    final results = await _entriesWhere(
      (t) => t.reading.equals(reading),
      cache,
    );
    _sortBySortOrder(results, cache);
    return results;
  }

  /// Search entries by expression OR reading.
  /// Used for the lookup bottom sheet when we don't know
  /// if the selection is kanji or kana.
  /// Exact expression matches are prioritized before reading-only matches.
  /// Within each match type, results follow dictionary sort order.
  Future<List<DictionaryEntry>> search(String term) async {
    final cache = await _ensureMetasCached();
    if (cache.enabledIds.isEmpty) return [];

    final results = await _entriesMatching([term], cache);
    _sortExactMatches(results, cache, {term});
    return results;
  }

  /// Returns `true` if [term] exists as an expression or reading in any
  /// enabled dictionary. Uses LIMIT 1 for efficiency — only checks existence,
  /// does not fetch full entry data.
  Future<bool> hasMatch(String term) async {
    final cache = await _ensureMetasCached();
    if (cache.enabledIds.isEmpty) return false;

    final query = _db.selectOnly(_db.dictionaryEntries)
      ..addColumns([_db.dictionaryEntries.id])
      ..where(
        (_db.dictionaryEntries.expression.equals(term) |
                _db.dictionaryEntries.reading.equals(term)) &
            _db.dictionaryEntries.dictionaryId.isIn(cache.enabledIds),
      )
      ..limit(1);

    final row = await query.getSingleOrNull();
    return row != null;
  }

  /// Returns the subset of [terms] that exist as an expression or reading in
  /// any enabled dictionary. Batched equivalent of calling [hasMatch] once per
  /// term — one round-trip instead of N.
  Future<Set<String>> matchingTerms(List<String> terms) async {
    if (terms.isEmpty) return const <String>{};

    final cache = await _ensureMetasCached();
    if (cache.enabledIds.isEmpty) return const <String>{};

    final termSet = terms.toSet();
    return {
      for (final (expression, reading) in await _wordsMatching(termSet, cache))
        for (final term in [expression, reading])
          if (termSet.contains(term)) term,
    };
  }

  /// The words spelled or read as one of [terms], without their rows.
  Future<Set<WordKey>> _wordsMatching(
    Set<String> terms,
    _MetasCache cache,
  ) async {
    final query = _db.selectOnly(_db.dictionaryEntries, distinct: true)
      ..addColumns([
        _db.dictionaryEntries.expression,
        _db.dictionaryEntries.reading,
      ])
      ..where(
        (_db.dictionaryEntries.expression.isIn(terms) |
                _db.dictionaryEntries.reading.isIn(terms)) &
            _db.dictionaryEntries.dictionaryId.isIn(cache.enabledIds),
      );

    return {
      for (final row in await query.get())
        (
          row.read(_db.dictionaryEntries.expression)!,
          row.read(_db.dictionaryEntries.reading)!,
        ),
    };
  }

  /// Search entries and include the dictionary name for each result.
  /// Exact expression matches are prioritized before reading-only matches.
  /// Within each match type, results are ordered by frequency rank (most
  /// common first), then by dictionary sort order as a tiebreaker.
  Future<List<DictionaryEntryWithSource>> searchWithSource(String term) =>
      searchMultipleWithSource([term]);

  /// Batch-query frequency ranks keyed by (expression, reading) pair, from
  /// the switched-on dictionaries only. A pair's rank comes from the highest
  /// dictionary in the user's list that ranks it.
  ///
  /// Lookup strategy per pair, inside one dictionary:
  /// 1. Prefer an exact (expression, reading) match in the Frequencies table.
  /// 2. Fall back to an exact surface-form rank for the result's expression
  ///    when the frequency source does not specify a reading.
  /// 3. If the searched term exactly matches the result's reading, allow an
  ///    exact surface-form rank for that searched kana term, unless another
  ///    of the [words] is the one it belongs to: 枢[くる] must not pass for as
  ///    common as 来る[くる].
  ///
  /// Importantly, this does not borrow the best rank from a different reading
  /// of the same expression. For example, `私/わっし` must not inherit the
  /// frequency rank of `私/わたし`.
  Future<Map<WordKey, int>> _getFrequencyRanks(
    Set<WordKey> words,
    Set<String> searchTerms,
    _MetasCache cache,
  ) async {
    if (words.isEmpty) return {};

    final expressions = <String>{
      for (final (expression, _) in words) expression,
      ...searchTerms.where((term) => term.isNotEmpty),
    }.toList();

    // Per dictionary, the lowest rank of each word. An empty reading stands
    // for the spelling, however it is read.
    final listedBy = <int, Map<WordKey, int>>{};
    // One query for any ordinary search, because a round trip to the database
    // isolate can take longer than the query. SQLite takes 32,766 variables.
    const batchSize = 30000;
    for (var i = 0; i < expressions.length; i += batchSize) {
      final batch = expressions.sublist(
        i,
        math.min(i + batchSize, expressions.length),
      );
      final query = _db.selectOnly(_db.frequencies)
        ..addColumns([
          _db.frequencies.expression,
          _db.frequencies.reading,
          _db.frequencies.frequencyRank,
          _db.frequencies.dictionaryId,
        ])
        // Switched-off dictionaries are dropped below, not here: filtering
        // dictionary_id in SQL made this query measurably slower.
        ..where(_db.frequencies.expression.isIn(batch));

      for (final row in await query.get()) {
        final dictionaryId = row.read(_db.frequencies.dictionaryId)!;
        if (!cache.enabledIds.contains(dictionaryId)) continue;
        final word = (
          row.read(_db.frequencies.expression)!,
          row.read(_db.frequencies.reading)!,
        );
        final rank = row.read(_db.frequencies.frequencyRank)!;
        final listed = listedBy[dictionaryId] ??= {};
        listed[word] = math.min(rank, listed[word] ?? rank);
      }
    }

    final ranks = <WordKey, int>{};
    for (final dictionaryId in cache.idsInOrder) {
      final listed = listedBy[dictionaryId];
      if (listed == null) continue;
      int? ownRank(WordKey word) => listed[word] ?? listed[(word.$1, '')];

      // The kana forms whose rank this dictionary has given to a word.
      final claimedKana = {
        for (final word in words)
          if (ownRank(word) != null) ...[word.$1, word.$2],
      };
      for (final word in words) {
        if (ranks.containsKey(word)) continue;
        final (_, reading) = word;
        final mayBorrow =
            searchTerms.contains(reading) && !claimedKana.contains(reading);
        final rank =
            ownRank(word) ?? (mayBorrow ? listed[(reading, '')] : null);
        if (rank != null) ranks[word] = rank;
      }
    }
    return ranks;
  }

  /// The words of [rows] with their frequency ranks. Words spelled like one of
  /// [exactTerms] come before those read like one, and more common words first
  /// among each.
  Future<List<DictionaryEntryWithSource>> _attachFrequencyRanks(
    List<DictionaryEntry> rows,
    Set<String> exactTerms,
    _MetasCache cache,
  ) async {
    // Equally common words stay in the order of their dictionaries.
    _sortBySortOrder(rows, cache);
    final words = _groupByWord(rows);
    final ranks = await _getFrequencyRanks(
      words.keys.toSet(),
      exactTerms,
      cache,
    );
    final order = _inOrder({
      for (final word in words.keys)
        word: (
          _exactMatchPriority(word, exactTerms),
          DictionaryEntryWithSource.sortFrequencyRank(ranks[word]),
        ),
    });
    return [
      for (final word in order)
        ..._withSource(words[word]!, ranks[word], cache),
    ];
  }

  /// The words of [places] by place, then by rank, then as they came.
  static List<WordKey> _inOrder(Map<WordKey, (int place, num rank)> places) {
    final words = [
      for (final (index, MapEntry(key: word, value: (place, rank)))
          in places.entries.indexed)
        (word: word, place: place, rank: rank, index: index),
    ];
    words.sort((a, b) {
      if (a.place != b.place) return a.place.compareTo(b.place);
      final byRank = a.rank.compareTo(b.rank);
      return byRank != 0 ? byRank : a.index.compareTo(b.index);
    });
    return [for (final placed in words) placed.word];
  }

  /// Search entries matching any of [terms] (by expression or reading).
  /// Exact expression matches are prioritized before reading-only matches.
  /// Within each match type, results are ordered by frequency rank.
  /// Useful for searching multiple deinflected candidate forms at once.
  Future<List<DictionaryEntryWithSource>> searchMultipleWithSource(
    List<String> terms,
  ) async {
    if (terms.isEmpty) return [];

    final cache = await _ensureMetasCached();
    if (cache.enabledIds.isEmpty) return [];

    return _attachFrequencyRanks(
      await _entriesMatching(terms, cache),
      terms.toSet(),
      cache,
    );
  }

  /// Search lookup terms with lookup-specific tiering.
  ///
  /// When a surface form is available, prioritize candidates derived from the
  /// tapped surface text before falling back to the parser's chosen base form.
  /// This keeps parser mistakes from dominating the lookup sheet while still
  /// preserving the parser guess as a fallback.
  Future<List<DictionaryEntryWithSource>> searchLookupWithSource(
    String primary, [
    String? secondary,
  ]) async {
    final surfaceTerm = secondary != null && secondary.isNotEmpty
        ? secondary
        : primary;
    if (surfaceTerm.isEmpty && primary.isEmpty) {
      return [];
    }

    final preferredFamily = _inferLookupFamily(primary);
    final primaryKanaTerms = <String>{};
    final exactSurfaceTerms = <String>{};
    final preferredSurfaceTerms = <String>{};
    final otherSurfaceTerms = <String>{};
    final parserTerms = <String>{};

    if (surfaceTerm.isNotEmpty) {
      exactSurfaceTerms.add(surfaceTerm);
      for (final candidate in deinflectDetailed(surfaceTerm)) {
        if (candidate.term == surfaceTerm) continue;
        if (preferredFamily != null && candidate.family == preferredFamily) {
          preferredSurfaceTerms.add(candidate.term);
        } else {
          otherSurfaceTerms.add(candidate.term);
        }
      }
    }

    if (primary.isNotEmpty) {
      final kanaPrimaryCoveredBySurface =
          secondary != null &&
          secondary.isNotEmpty &&
          isKanaOnly(primary) &&
          (exactSurfaceTerms.contains(primary) ||
              preferredSurfaceTerms.contains(primary) ||
              otherSurfaceTerms.contains(primary));
      if (!kanaPrimaryCoveredBySurface &&
          secondary != null &&
          secondary.isNotEmpty &&
          isKanaOnly(primary)) {
        primaryKanaTerms.add(primary);
      }

      final alreadyCovered =
          primaryKanaTerms.contains(primary) ||
          exactSurfaceTerms.contains(primary) ||
          preferredSurfaceTerms.contains(primary) ||
          otherSurfaceTerms.contains(primary);
      if (!alreadyCovered) {
        parserTerms.add(primary);
      }
    }

    final tierSets = <Set<String>>[
      primaryKanaTerms,
      exactSurfaceTerms,
      preferredSurfaceTerms,
      otherSurfaceTerms,
      parserTerms,
    ];

    final results = await _searchLookupTiers(tierSets);
    if (results.isNotEmpty) return results;

    // Words written in katakana for style (ヤツ, カワイカッタ) are listed in
    // hiragana. Only try that when the katakana form found nothing, so a
    // loanword like ハム doesn't pick up unrelated words (食む).
    final hiraganaPrimary = katakanaToHiragana(primary);
    final hiraganaSurface = katakanaToHiragana(surfaceTerm);
    if (hiraganaPrimary == primary && hiraganaSurface == surfaceTerm) {
      return results;
    }
    return searchLookupWithSource(
      hiraganaPrimary,
      secondary == null ? null : hiraganaSurface,
    );
  }

  Future<List<DictionaryEntryWithSource>> _searchLookupTiers(
    List<Set<String>> tierSets,
  ) async {
    if (kUseBatchedDictionaryLookup) {
      return _searchLookupTiersBatched(tierSets);
    }

    return _mergeLookupTiers([
      for (final tier in tierSets)
        if (tier.isNotEmpty) await searchMultipleWithSource(tier.toList()),
    ]);
  }

  /// Batched equivalent of the per-tier `searchMultipleWithSource` fan-out.
  /// Runs ONE entry-level SQL query for the union of all tier terms, partitions
  /// rows into their originating tier (minimum tier index across the row's
  /// expression and reading — matches the first-seen dedup behavior in
  /// [_mergeLookupTiers]), and then delegates to the unchanged frequency-rank
  /// and merge pipeline so ordering is identical to the legacy path.
  Future<List<DictionaryEntryWithSource>> _searchLookupTiersBatched(
    List<Set<String>> tierSets,
  ) async {
    // Build term → tier index. The `searchLookupWithSource` call site
    // guarantees each term appears in exactly one tier.
    final termToTier = <String, int>{};
    final allTerms = <String>{};
    for (var i = 0; i < tierSets.length; i++) {
      for (final term in tierSets[i]) {
        termToTier[term] = i;
        allTerms.add(term);
      }
    }
    if (allTerms.isEmpty) return const [];

    final cache = await _ensureMetasCached();
    if (cache.enabledIds.isEmpty) return const [];

    final combined = await _entriesMatching(allTerms, cache);

    // Partition combined results into per-tier buckets. Each row goes into
    // the minimum tier index across its matched columns, which is what
    // `_mergeLookupTiers` (first-seen wins) would have produced when each
    // tier ran separately.
    final buckets = [for (final _ in tierSets) <DictionaryEntry>[]];
    for (final row in combined) {
      final exprTier = termToTier[row.expression];
      final readingTier = termToTier[row.reading];
      final int tier;
      if (exprTier != null && readingTier != null) {
        tier = exprTier < readingTier ? exprTier : readingTier;
      } else {
        tier = exprTier ?? readingTier!;
      }
      buckets[tier].add(row);
    }

    final ranked = <List<DictionaryEntryWithSource>>[];
    for (var i = 0; i < buckets.length; i++) {
      if (buckets[i].isEmpty) continue;
      ranked.add(await _attachFrequencyRanks(buckets[i], tierSets[i], cache));
    }

    return _mergeLookupTiers(ranked);
  }

  DeinflectionFamily? _inferLookupFamily(String primary) {
    if (primary.isEmpty) return null;
    final lastChar = primary[primary.length - 1];
    if (_adjectiveEndingChars.contains(lastChar)) {
      return DeinflectionFamily.adjective;
    }
    if (_verbalEndingChars.contains(lastChar)) {
      return DeinflectionFamily.verbal;
    }
    return null;
  }

  List<DictionaryEntryWithSource> _mergeLookupTiers(
    List<List<DictionaryEntryWithSource>> tiers,
  ) {
    final merged = <DictionaryEntryWithSource>[];
    final seenIds = <int>{};

    for (final tier in tiers) {
      for (final result in tier) {
        if (seenIds.add(result.entry.id)) {
          merged.add(result);
        }
      }
    }

    return merged;
  }

  /// Prefix search: expression or reading starts with [term], most common
  /// words first. Returns up to [limit] results from enabled dictionaries.
  Future<List<DictionaryEntryWithSource>> prefixSearchWithSource(
    String term, {
    int limit = 50,
  }) async {
    if (term.isEmpty) return [];

    final cache = await _ensureMetasCached();
    if (cache.enabledIds.isEmpty) return [];

    final rows = await _halfTypedRows(
      letterVariants(term),
      cache,
      limit: limit,
    );
    final results = await _arrange(
      cache,
      rows: rows,
      tiers: {for (final word in rows.keys) word: SearchTier.halfTyped},
    );
    return results.take(limit).toList();
  }

  /// Everything the search screen shows for [input]: Japanese in any script,
  /// romaji, or English. Words are ordered by [SearchTier], and by frequency
  /// within a tier. Each word comes with all its rows, whichever of them
  /// matched.
  ///
  /// [hideEnglishHeadwords] leaves out the words of English-Japanese
  /// dictionaries ([isEnglishHeadword]): "dog" finds 犬, not dog.
  Future<List<DictionaryEntryWithSource>> fuzzySearchWithSource(
    String input, {
    bool hideEnglishHeadwords = false,
  }) async {
    final asTyped = foldSearchInput(input).trim();
    if (asTyped.isEmpty) return [];
    final bare = withoutOuterPunctuation(asTyped);
    final term = bare.isEmpty ? asTyped : bare;

    final cache = await _ensureMetasCached();
    if (cache.enabledIds.isEmpty) return [];

    // Neither half needs the other, so their queries overlap. An error waits
    // for the await below.
    final definitions = latinLetterPattern.hasMatch(term)
        ? _matchDefinitions(
            term,
            cache,
            hideEnglishHeadwords: hideEnglishHeadwords,
          )
        : Future.value(const <WordKey, GlossMatch>{});
    definitions.ignore();

    final search = TypedSearch(term, asTyped: asTyped);
    final rows = _groupByWord(await _entriesMatching(search.terms, cache));
    if (hideEnglishHeadwords) {
      rows.removeWhere((word, _) => isEnglishHeadword(word));
    }
    final tiers = search.place(
      rows,
      classTaggedIds: await cache.classTaggedIds(
        () => _classTaggedDictionaries(cache),
      ),
    );

    final halfTyped = await _halfTypedRows(
      search.prefixes,
      cache,
      limit: _maxHalfTypedWords,
      skip: tiers.keys.toSet(),
      hideEnglishHeadwords: hideEnglishHeadwords,
    );
    rows.addAll(halfTyped);
    for (final word in halfTyped.keys) {
      tiers[word] = SearchTier.halfTyped;
    }

    final sentence = <WordKey, int>{};
    // Kana that starts a word (しりと) is not a sentence, however MeCab splits
    // it. With kanji it may be both: 日本の starts a title.
    final maySplit = halfTyped.isEmpty || term.runes.any(isKanji);
    if (maySplit &&
        tiers.values.every(
          (tier) =>
              tier == SearchTier.singleKanji || tier == SearchTier.halfTyped,
        )) {
      final words = await _wordsOfSentence(
        term,
        cache,
        hideEnglishHeadwords: hideEnglishHeadwords,
      );
      for (final word in words) {
        if (tiers[word] == SearchTier.halfTyped) continue;
        sentence[word] = sentence.length;
        tiers[word] = SearchTier.sentenceWord;
      }
      rows.addAll(_groupByWord(await _entriesSpelled(sentence.keys, cache)));
    }

    return _arrange(
      cache,
      rows: rows,
      tiers: tiers,
      sentence: sentence,
      definitions: await definitions,
      searchTerms: search.terms,
      readsAsRomaji: search.readsAsRomaji,
    );
  }

  /// The words of a Japanese [sentence], in order.
  Future<List<WordKey>> _wordsOfSentence(
    String sentence,
    _MetasCache cache, {
    required bool hideEnglishHeadwords,
  }) async {
    if (!japaneseRunPattern.hasMatch(sentence)) return const [];
    final tokens = _tokenize?.call(
      sentence.substring(0, math.min(sentence.length, _maxSentenceLength)),
    );
    if (tokens == null || tokens.isEmpty) return const [];

    final words = SentenceWords(tokens);
    final found = await _wordsMatching(words.terms, cache);
    if (hideEnglishHeadwords) found.removeWhere(isEnglishHeadword);
    final ranks = await _getFrequencyRanks(found, const {}, cache);
    return words.pick(
      found,
      (word) => DictionaryEntryWithSource.sortFrequencyRank(ranks[word]),
    );
  }

  /// More of a pasted text than this makes a list nobody reads to the end.
  static const _maxSentenceLength = 200;

  Map<WordKey, List<DictionaryEntry>> _groupByWord(List<DictionaryEntry> rows) {
    final words = <WordKey, List<DictionaryEntry>>{};
    for (final row in rows) {
      (words[wordOf(row)] ??= []).add(row);
    }
    return words;
  }

  /// The enabled dictionaries that say how their words conjugate. An entry
  /// of theirs without a rule does not conjugate at all; in any other
  /// dictionary it says nothing.
  Future<Set<int>> _classTaggedDictionaries(_MetasCache cache) async {
    final entries = _db.dictionaryEntries;
    final query = _db.selectOnly(entries, distinct: true)
      ..addColumns([entries.dictionaryId])
      // Words every dictionary has: looking for a rule on any entry would
      // read the whole table when there is none.
      ..where(
        entries.expression.isIn(const ['する', '行く', '食べる', '見る', '高い']) &
            entries.rules.equals('').not(),
      );
    return {
      for (final row in await query.get()) row.read(entries.dictionaryId)!,
    };
  }

  /// Orders words and pairs their rows with their dictionary and frequency.
  ///
  /// [tiers] are the words found in Japanese, whose [rows] are loaded.
  /// [sentence] has the place of each [SearchTier.sentenceWord].
  /// [definitions] are the words found in English: they are placed here, once
  /// their frequency is known, and only the best of them are loaded.
  Future<List<DictionaryEntryWithSource>> _arrange(
    _MetasCache cache, {
    Map<WordKey, List<DictionaryEntry>> rows = const {},
    Map<WordKey, SearchTier> tiers = const {},
    Map<WordKey, int> sentence = const {},
    Map<WordKey, GlossMatch> definitions = const {},
    Set<String> searchTerms = const {},
    bool readsAsRomaji = false,
  }) async {
    final ranks = await _getFrequencyRanks(
      // All rows, those of words without a tier too: a kana form's frequency
      // may be theirs.
      {...rows.keys, ...definitions.keys},
      searchTerms,
      cache,
    );

    final places = <WordKey, (int, num)>{
      for (final MapEntry(key: word, value: match) in definitions.entries)
        word: _placeTranslation(
          match,
          ranks[word],
          readsAsRomaji: readsAsRomaji,
        ),
    };
    for (final MapEntry(key: word, value: tier) in tiers.entries) {
      final translation = places[word];
      if (translation == null || tier.index < translation.$1) {
        places[word] = (
          tier.index,
          sentence[word] ??
              DictionaryEntryWithSource.sortFrequencyRank(ranks[word]),
        );
      }
    }

    final words = _inOrder(places);
    final translations = words
        .where((word) => !tiers.containsKey(word))
        .take(_maxTranslations)
        .toSet();
    final loaded = {
      ...rows,
      ..._groupByWord(await _entriesSpelled(translations, cache)),
    };
    return [
      for (final word in words)
        if (tiers.containsKey(word) || translations.contains(word))
          ..._withSource(loaded[word] ?? [], ranks[word], cache),
    ];
  }

  /// How many words found only through their definitions are shown.
  static const _maxTranslations = 100;

  /// Where a word found through its definitions goes, and its rank there.
  static (int, num) _placeTranslation(
    GlossMatch match,
    int? rank, {
    required bool readsAsRomaji,
  }) {
    if (readsAsRomaji &&
        match.isHeadline &&
        rank != null &&
        rank <= DictionaryEntryWithSource.veryCommonRank) {
      return (SearchTier.typedReading.index, rank);
    }
    final effective = match.effectiveRank(rank);
    // A common enough word is worth more than a rare one that merely starts
    // with the input.
    final isTranslation =
        match.isWholeGloss || effective <= DictionaryEntryWithSource.commonRank;
    return (
      (isTranslation ? SearchTier.translation : SearchTier.mention).index,
      effective,
    );
  }

  static const _maxHalfTypedWords = 30;

  /// The [limit] most common words, [skip] aside, whose expression or reading
  /// starts with one of [prefixes]. Words the frequency lists do not have
  /// only fill up the rest, shortest first.
  Future<Map<WordKey, List<DictionaryEntry>>> _halfTypedRows(
    Set<String> prefixes,
    _MetasCache cache, {
    required int limit,
    Set<WordKey> skip = const {},
    bool hideEnglishHeadwords = false,
  }) async {
    bool isUnwanted(WordKey word) =>
        skip.contains(word) ||
        (hideEnglishHeadwords && isEnglishHeadword(word));

    final found = <WordKey, List<DictionaryEntry>>{};
    for (final (table, sortBy) in <(String, String Function(String))>[
      ('frequencies', (_) => cache.frequencyOrder),
      ('dictionary_entries', (column) => 'length($column)'),
    ]) {
      final candidates = {
        for (final word in await _wordsStartingWith(
          prefixes,
          table: table,
          sortBy: sortBy,
          cache: cache,
          // Twice as many as needed: the dictionaries may not have all of
          // them, and JMdict has a row for each sense.
          rowLimit: (limit + skip.length) * 2,
          hideEnglishHeadwords: hideEnglishHeadwords,
        ))
          if (!skip.contains(word)) word,
      }.toList();

      // A batch at a time, because the first one is usually enough and every
      // row brings its whole definition along.
      for (var i = 0; i < candidates.length; i += limit) {
        final batch = candidates.sublist(
          i,
          math.min(i + limit, candidates.length),
        );
        final rows = _groupByWord(await _entriesSpelled(batch, cache));
        for (final (expression, reading) in batch) {
          for (final MapEntry(key: word, value: entries) in rows.entries) {
            if (word.$1 != expression || isUnwanted(word)) continue;
            // A frequency list gives no reading for words written in kana.
            if (reading.isNotEmpty && reading != word.$2) continue;
            found[word] = entries;
            if (found.length == limit) return found;
          }
        }
      }
    }
    return found;
  }

  /// The words in the first [rowLimit] rows of [table] whose expression or
  /// reading starts with one of [prefixes], in the order of [sortBy], an SQL
  /// expression for the column that matched.
  ///
  /// Each range ([prefixUpperBound]) is a query of its own: one long OR makes
  /// SQLite give up on the indexes (measured on JMdict: 11 terms turned
  /// "konnyaku" from 7 ms into 480 ms). A prefix of one kana has tens of
  /// thousands of rows, so only their ids are sorted, and only the first ones
  /// are read.
  Future<List<WordKey>> _wordsStartingWith(
    Set<String> prefixes, {
    required String table,
    required String Function(String column) sortBy,
    required _MetasCache cache,
    required int rowLimit,
    required bool hideEnglishHeadwords,
  }) async {
    // Only words that start with a Latin letter need the look at the row.
    // Frequency lists use the plain letters for Japanese words too (CD).
    String wantedOnly(String prefix) =>
        hideEnglishHeadwords &&
            table == 'dictionary_entries' &&
            latinLetterPattern.hasMatch(prefix)
        ? ' AND NOT $isEnglishHeadwordSql'
        : '';
    final ranges = [
      for (final prefix in prefixes)
        for (final column in const ['expression', 'reading'])
          (
            sql:
                'SELECT id, ${sortBy(column)} AS sort FROM $table '
                'WHERE $column >= ? AND $column < ? '
                'AND dictionary_id IN (${cache.enabledIdList})'
                '${wantedOnly(prefix)}',
            from: prefix,
            // Nothing sorts after U+10FFFF.
            to: prefixUpperBound(prefix) ?? '\u{10FFFF}',
          ),
    ];
    final rows = await _db
        .customSelect(
          'SELECT word.expression, word.reading FROM ('
          '${ranges.map((range) => range.sql).join(' UNION ALL ')} '
          'ORDER BY sort, id LIMIT ?'
          ') first JOIN $table word ON word.id = first.id '
          'ORDER BY first.sort, first.id',
          variables: [
            for (final range in ranges) ...[
              Variable.withString(range.from),
              Variable.withString(range.to),
            ],
            Variable.withInt(rowLimit),
          ],
        )
        .get();
    return [
      for (final row in rows)
        (row.read<String>('expression'), row.read<String>('reading')),
    ];
  }

  /// Direct English definition lookup. Results are in the order the search
  /// screen lists translations: how close the best definition is to [term],
  /// weighed against how common the word is.
  Future<List<DictionaryEntryWithSource>> glossarySearchWithSource(
    String term, {
    int limit = 30,
  }) async {
    final cache = await _ensureMetasCached();
    if (cache.enabledIds.isEmpty) return [];

    final results = await _arrange(
      cache,
      definitions: await _matchDefinitions(term, cache),
    );
    return results.take(limit).toList();
  }

  /// The words whose definitions hold the English [input], each with its best
  /// definition.
  ///
  /// Words are matched on the dictionary_entries_fts FTS5 index, which knows
  /// word boundaries ("run" does not match "prune") and word stems. Up to
  /// [_fewMatches] rows are all read. The beginning of a word can have tens of
  /// thousands, and then only three kinds are: rows of the most common words,
  /// rows with a definition that is the input and nothing else, and, while
  /// there is room for more, the ones FTS5 ranks best.
  Future<Map<WordKey, GlossMatch>> _matchDefinitions(
    String input,
    _MetasCache cache, {
    bool hideEnglishHeadwords = false,
  }) async {
    final term = normalizeEnglish(input);
    // FTS5 rejects phrases without a letter or digit.
    if (term == null) return const {};
    final baseForms = englishBaseForms(term);

    final matches = <WordKey, GlossMatch>{};
    void judge(List<QueryRow> rows) {
      for (final row in rows) {
        final word = (
          row.read<String>('expression'),
          row.read<String>('reading'),
        );
        if (hideEnglishHeadwords && isEnglishHeadword(word)) continue;
        final match =
            matchGloss(
              row.read<String>('search_text'),
              // JMdict has a row per sense and starts its tags with the
              // sense's number ("7 v5r vt uk").
              sense:
                  int.tryParse(
                    row.read<String>('definition_tags').split(' ').first,
                  ) ??
                  1,
              term: term,
              baseForms: baseForms,
            ) ??
            GlossMatch.stemOnly;
        final best = matches[word];
        if (best == null || match.cost < best.cost) matches[word] = match;
      }
    }

    // The last word may still be half typed. A single letter matches as a
    // whole word instead: "r"* would match every definition with an r… word,
    // while a standalone "r"/"i" still finds アール/私.
    final query = [
      _ftsPhrase(term) + (term.length > 1 ? '*' : ''),
      ...baseForms.map(_ftsPhrase),
    ].join(' OR ');

    final matchingIds = await _db
        .customSelect(
          'SELECT count(*) AS matches, group_concat(rowid) AS ids '
          'FROM dictionary_entries_fts WHERE dictionary_entries_fts MATCH ?',
          variables: [Variable.withString(query)],
        )
        .getSingle();
    final ids = matchingIds.read<String?>('ids');
    if (ids == null || matchingIds.read<int>('matches') <= _fewMatches) {
      judge(await _definitionRows(cache, match: query, tail: _shortestFirst));
      final whole = matches.values.where((match) => match.hasWholeWord);
      if (whole.length < _enoughWholeWords) {
        judge(await _definitionsOfUnfinishedWord(term, query, cache));
      }
      return matches;
    }

    final commonIds = _commonIdsIn(
      ids,
      await cache.commonEntries(() => _commonEntries(cache)),
    );
    if (commonIds.isNotEmpty) {
      judge(
        await _definitionRows(
          cache,
          condition: 'de.id IN (${commonIds.join(', ')})',
        ),
      );
    }
    judge(await _wholeDefinitionRows([term, ...baseForms], cache));
    if (matches.length < _maxTranslations) {
      judge(
        await _definitionRows(
          cache,
          match: query,
          // Nothing after rank: a second key would read every matching row.
          tail: 'ORDER BY rank LIMIT $_maxTranslations',
        ),
      );
    }
    return matches;
  }

  /// Reading this many rows is faster than finding out which ones matter: with
  /// nothing in the disk cache, the list of common words alone takes a second.
  static const _fewMatches = 2000;

  /// With fewer definitions than this that have the input as a word, it may be
  /// half typed: "mornin'" is in one, on the way to morning.
  static const _enoughWholeWords = 5;

  /// Decides between words that are equally good answers.
  static const _shortestFirst = 'ORDER BY length(de.search_text), de.id';

  /// The columns [_matchDefinitions] judges, of the rows the text index finds
  /// for [match] and that meet [condition], an SQL expression with
  /// [arguments]. [tail] orders and limits them.
  Future<List<QueryRow>> _definitionRows(
    _MetasCache cache, {
    String? match,
    String? condition,
    List<String> arguments = const [],
    String tail = '',
  }) {
    final source = match == null
        ? 'dictionary_entries de'
        : 'dictionary_entries_fts JOIN dictionary_entries de '
              'ON de.id = dictionary_entries_fts.rowid';
    final conditions = [
      if (match != null) 'dictionary_entries_fts MATCH ?',
      'de.dictionary_id IN (${cache.enabledIdList})',
      if (condition != null) '($condition)',
    ];
    return _db
        .customSelect(
          'SELECT de.expression, de.reading, de.definition_tags, '
          'de.search_text FROM $source '
          'WHERE ${conditions.join(' AND ')} $tail',
          variables: [?match, ...arguments].map(Variable.withString).toList(),
        )
        .get();
  }

  /// The rows with one of [words] as a whole definition, shortest first.
  Future<List<QueryRow>> _wholeDefinitionRows(
    List<String> words,
    _MetasCache cache,
  ) {
    final conditions = <String>[];
    final arguments = <String>[];
    final isDefinition = wholeGlossStarts
        .map((_) => 'instr(char(10) || de.search_text || char(10), ?) > 0')
        .join(' OR ');
    for (final word in words) {
      for (final end in wholeGlossEnds) {
        // The first test is no more than a quick look: most rows do not have
        // the word at the end of a definition at all.
        conditions.add(
          '(instr(de.search_text || char(10), ?) > 0 AND ($isDefinition))',
        );
        arguments.addAll([
          '$word$end',
          for (final start in wholeGlossStarts) '$start$word$end',
        ]);
      }
    }
    return _definitionRows(
      cache,
      match: words.map(_ftsPhrase).join(' OR '),
      condition: conditions.join(' OR '),
      arguments: arguments,
      tail: _shortestFirst,
    );
  }

  /// The rows with a word that starts with the unfinished last word of [term],
  /// and that the text index only knows by a shorter stem
  /// ([stemsOfUnfinished]). The text itself tells which rows have what was
  /// typed. Leaves out the rows [found] by the first query.
  Future<List<QueryRow>> _definitionsOfUnfinishedWord(
    String term,
    String found,
    _MetasCache cache,
  ) async {
    final stems = stemsOfUnfinished(term);
    if (stems.isEmpty) return const [];
    return _definitionRows(
      cache,
      match: '(${stems.map(_ftsPhrase).join(' OR ')}) NOT ($found)',
      condition: 'instr(de.search_text, ?) > 0',
      arguments: [term],
      tail: '$_shortestFirst LIMIT $_fewMatches',
    );
  }

  /// The rows of the very common words by id, with their place among them. A
  /// broad English search must not miss these, and the text index cannot tell
  /// which they are.
  ///
  /// Every index here holds all the columns that are asked for. Fetching the
  /// 16,000 rows themselves, from all over a large table, took a second longer
  /// on an emulator with nothing in the disk cache.
  Future<Map<int, int>> _commonEntries(_MetasCache cache) async {
    // As one text rather than 16,000 row objects.
    final row = await _db
        .customSelect(
          'SELECT group_concat(id) AS ids FROM ('
          'SELECT de.id AS id FROM ('
          'SELECT expression, reading, MIN(${cache.frequencyOrder}) AS place '
          'FROM frequencies '
          'WHERE frequency_rank <= ${DictionaryEntryWithSource.veryCommonRank} '
          'AND dictionary_id IN (${cache.enabledIdList}) '
          'GROUP BY expression, reading '
          // Caps a list that grades words 1 to 5, where all are under the rank.
          'ORDER BY place LIMIT ${2 * DictionaryEntryWithSource.veryCommonRank}'
          ') common CROSS JOIN dictionary_entries de '
          'ON de.expression = common.expression '
          'WHERE de.dictionary_id IN (${cache.enabledIdList}) '
          "AND (common.reading = '' OR EXISTS ("
          'SELECT 1 FROM dictionary_entries same '
          'WHERE same.reading = common.reading '
          // The + keeps SQLite from fetching the row by its id.
          'AND same.dictionary_id = de.dictionary_id AND +same.id = de.id)) '
          'GROUP BY de.id ORDER BY MIN(common.place), de.id)',
        )
        .getSingle();
    final ids = row.read<String?>('ids');
    return {
      if (ids != null)
        for (final (place, id) in ids.split(',').indexed) int.parse(id): place,
    };
  }

  /// The ids in [idList] (comma-separated) that [commonEntries] has, the most
  /// common 300. Read digit by digit: the list can hold 50,000 ids, and this
  /// runs on the UI isolate.
  static List<int> _commonIdsIn(String idList, Map<int, int> commonEntries) {
    if (commonEntries.isEmpty) return const [];
    final found = <int>[];
    var id = 0;
    for (var i = 0; i <= idList.length; i++) {
      final digit = i < idList.length ? idList.codeUnitAt(i) - 0x30 : -1;
      if (digit >= 0) {
        id = id * 10 + digit;
      } else {
        if (commonEntries.containsKey(id)) found.add(id);
        id = 0;
      }
    }
    found.sort((a, b) => commonEntries[a]!.compareTo(commonEntries[b]!));
    return found.take(300).toList();
  }

  /// [words] as an FTS5 phrase, which matches them next to each other.
  /// Embedded quotes are escaped by doubling, which also neutralizes FTS
  /// query syntax.
  static String _ftsPhrase(String words) => '"${words.replaceAll('"', '""')}"';

  /// Search pitch accents by expression.
  /// Only returns results from enabled dictionaries, ordered by dictionary sort order.
  Future<List<PitchAccentResult>> searchPitchAccents(String expression) async {
    final results = await searchPitchAccentsBatch([expression]);
    return results[expression] ?? const [];
  }

  /// Search pitch accents for multiple expressions in a single query.
  ///
  /// Only returns results from enabled dictionaries. Each expression's results
  /// are ordered by dictionary sort order and grouped under that expression.
  Future<Map<String, List<PitchAccentResult>>> searchPitchAccentsBatch(
    Iterable<String> expressions,
  ) async {
    final uniqueExpressions = LinkedHashSet<String>.from(
      expressions.where((expression) => expression.isNotEmpty),
    );
    if (uniqueExpressions.isEmpty) return const {};

    final cache = await _ensureMetasCached();
    if (cache.enabledIds.isEmpty) return const {};

    final expressionOrder = <String, int>{};
    var expressionIndex = 0;
    for (final expression in uniqueExpressions) {
      expressionOrder[expression] = expressionIndex++;
    }

    final query = _db.select(_db.pitchAccents)
      ..where(
        (t) =>
            t.expression.isIn(uniqueExpressions.toList()) &
            t.dictionaryId.isIn(cache.enabledIds),
      );

    final rows = await query.get();
    rows.sort((a, b) {
      final expressionCompare = (expressionOrder[a.expression] ?? 0).compareTo(
        expressionOrder[b.expression] ?? 0,
      );
      if (expressionCompare != 0) {
        return expressionCompare;
      }

      return cache.compare(a.dictionaryId, b.dictionaryId);
    });

    final results = <String, List<PitchAccentResult>>{};
    for (final pitch in rows) {
      (results[pitch.expression] ??= []).add(
        PitchAccentResult(
          reading: pitch.reading,
          downstepPosition: pitch.downstepPosition,
          dictionaryName: cache.names[pitch.dictionaryId] ?? '',
          dictionaryId: pitch.dictionaryId,
        ),
      );
    }

    return results;
  }

  static const _verbalEndingChars = {
    'う',
    'く',
    'ぐ',
    'す',
    'つ',
    'ぬ',
    'ぶ',
    'む',
    'る',
  };
  static const _adjectiveEndingChars = {'い'};
}
