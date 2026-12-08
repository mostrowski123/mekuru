// ignore_for_file: discarded_futures
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/core/utils/japanese_text.dart';
import 'package:mekuru/features/dictionary/data/services/dictionary_query_service.dart';
import 'package:mekuru/features/dictionary/presentation/providers/dictionary_providers.dart';
import 'package:mekuru/features/dictionary/presentation/screens/dictionary_manager_screen.dart';
import 'package:mekuru/features/dictionary/presentation/widgets/handwriting_pad.dart';
import 'package:mekuru/features/dictionary/presentation/widgets/kanji_input.dart';
import 'package:mekuru/features/dictionary/presentation/widgets/kanji_stroke_order.dart';
import 'package:mekuru/features/dictionary/presentation/widgets/radical_picker.dart';
import 'package:mekuru/features/dictionary/presentation/widgets/user_definition_dialog.dart';
import 'package:mekuru/features/settings/presentation/providers/app_settings_providers.dart';
import 'package:mekuru/features/settings/presentation/screens/downloads_screen.dart';
import 'package:mekuru/features/settings/presentation/widgets/starter_pack_card.dart';
import 'package:mekuru/l10n/l10n.dart';
import 'package:mekuru/shared/widgets/grouped_dictionary_entry_card.dart';
import 'package:mekuru/shared/utils/app_routes.dart';
import 'package:mekuru/shared/utils/text_insert.dart';
import 'package:mekuru/shared/widgets/glass_tab_bar.dart';
import 'package:mekuru/shared/widgets/load_failed_text.dart';

/// Dictionary search screen with live fuzzy search.
///
/// Supports kanji, hiragana, katakana, and romaji input.
/// When [initialQuery] is provided (e.g., from tapping a word in a definition),
/// the search is triggered immediately and the screen shows a back button.
class DictionarySearchScreen extends ConsumerStatefulWidget {
  const DictionarySearchScreen({super.key, this.initialQuery, this.depth = 0});

  final String? initialQuery;

  /// How many words were tapped in definitions to get here: 0 for a search
  /// opened directly, 1 for a word tapped in the lookup sheet or on a
  /// search screen of depth 0, and so on.
  final int depth;

  @override
  DictionarySearchScreenState createState() => DictionarySearchScreenState();
}

class DictionarySearchScreenState extends ConsumerState<DictionarySearchScreen>
    with WidgetsBindingObserver {
  static final _latinPattern = RegExp(r'[a-zA-Z]');

  late final TextEditingController _controller;
  late final FocusNode _searchFocusNode;
  late final SearchHistoryNotifier _historyNotifier;
  Timer? _debounce;
  Timer? _historyDebounce;
  List<_GroupedSearchResultData>? _groupedResults;
  bool _isSearching = false;
  String _lastQuery = '';
  // Bumped on every edit and every search so a request that finishes after
  // the field changed (or after a re-search of the same text) is discarded.
  int _searchSeq = 0;
  // The query whose results are on screen. Keys the list, so a new result
  // set starts at the top while a refresh of the same query (dictionary or
  // filter toggles) keeps its scroll position.
  String _resultsQuery = '';
  bool _autoCommitNextResult = false;

  /// Request focus on the search field (e.g. when the tab becomes visible).
  ///
  /// A short delay ensures the platform input connection is ready,
  /// which is necessary for the soft keyboard to appear on cold start.
  Future<void> requestSearchFocus() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (mounted) {
      _searchFocusNode.requestFocus();
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = TextEditingController(text: widget.initialQuery ?? '');
    _searchFocusNode = FocusNode();
    // Cache so dispose() can save history without touching `ref` post-unmount.
    _historyNotifier = ref.read(searchHistoryProvider.notifier);
    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      // Reader-initiated lookups (e.g., tapping a word in the EPUB) should
      // auto-save once results come back, since the tap itself is intent.
      _autoCommitNextResult = true;
      // Trigger initial search after build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _performSearch(widget.initialQuery!);
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // Riverpod forbids provider mutations inside lifecycle methods; defer the
    // commit so the addSearch state change happens after the tree finalizes.
    // Swallow errors: in tests the container may be disposed before the
    // microtask runs, and at app shutdown losing the last entry is harmless.
    if (_lastQuery.isNotEmpty && (_groupedResults?.isNotEmpty ?? false)) {
      final term = _lastQuery;
      final notifier = _historyNotifier;
      scheduleMicrotask(() {
        try {
          notifier.addSearch(term);
        } catch (_) {}
      });
    }
    _debounce?.cancel();
    _historyDebounce?.cancel();
    _controller.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    handleLifecycleStateChanged(state);
  }

  /// Lifecycle dispatcher split out so tests can drive transitions directly
  /// instead of routing through the binding (which fans out to every observer).
  @visibleForTesting
  void handleLifecycleStateChanged(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        _commitToHistory();
      case AppLifecycleState.resumed:
        _restoreKeyboardIfFocused();
    }
  }

  /// On Android the focus state survives backgrounding but the soft keyboard
  /// does not. `requestFocus` is a no-op when focus is already held, so we
  /// drop focus and re-claim it to force a fresh input connection.
  void _restoreKeyboardIfFocused() {
    if (!_searchFocusNode.hasFocus) return;
    _searchFocusNode.unfocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocusNode.requestFocus();
    });
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _historyDebounce?.cancel();
    _searchSeq++;
    // Any user-driven edit invalidates a pending reader-initiated auto-commit.
    _autoCommitNextResult = false;
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _groupedResults = null;
        _isSearching = false;
        _lastQuery = '';
      });
      return;
    }
    setState(() => _isSearching = true);
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _performSearch(trimmed);
    });
    // Pause-to-commit. If the 300ms search hasn't landed yet, _commitToHistory
    // no-ops cleanly; the tab-switch and lifecycle paths backstop that gap.
    _historyDebounce = Timer(const Duration(milliseconds: 1500), () {
      _commitToHistory();
    });
  }

  void _commitToHistory() {
    if (_lastQuery.isEmpty) return;
    if (_groupedResults?.isNotEmpty != true) return;
    _historyNotifier.addSearch(_lastQuery);
  }

  /// Public hook so the parent shell can commit when the user navigates away
  /// from the dictionary tab (the screen stays mounted inside IndexedStack).
  void commitHistoryIfNeeded() => _commitToHistory();

  void _clearSearch() {
    _historyDebounce?.cancel();
    _controller.clear();
    _onSearchChanged('');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _searchFocusNode.requestFocus();
      }
    });
  }

  /// Opens a way to enter kanji (the radical picker or the draw pad) over
  /// the screen, leaving the search field in view. Each kanji picked goes in
  /// at the cursor and searches.
  Future<void> _openKanjiInput(KanjiInput input) async {
    _searchFocusNode.unfocus();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.65,
        child: input.build(
          onPicked: (kanji) => _insertKanji(kanji, input),
          onDone: Navigator.of(context).pop,
        ),
      ),
    );
  }

  void _insertKanji(String kanji, KanjiInput input) {
    insertAtCursor(_controller, kanji);
    _onSearchChanged(_controller.text);
    logKanjiPicked(input, from: 'search');
  }

  Future<void> _performSearch(String term) async {
    if (!mounted) return;
    _lastQuery = term;
    final seq = ++_searchSeq;
    setState(() => _isSearching = true);

    try {
      // Read before the await: the search can wait seconds on a busy
      // database, and the user may have left this screen by then.
      final queryService = ref.read(dictionaryQueryServiceProvider);
      final filterRomanLetters = ref.read(filterRomanLettersProvider);
      var results = await queryService.fuzzySearchWithSource(term);
      // Left or superseded: skip the follow-up query. A newer search owns
      // _isSearching.
      if (!mounted || seq != _searchSeq) return;

      // Apply Roman letter filter if enabled
      if (filterRomanLetters) {
        results = results
            .where((r) => !_latinPattern.hasMatch(r.entry.expression))
            .toList();
      }

      final groupedResults = await _buildGroupedResults(
        results,
        queryService: queryService,
      );

      // Only update if this is still the latest request
      if (mounted && seq == _searchSeq) {
        logUsage(
          'dictionary.search',
          attrs: {'result_count': results.length, 'query_length': term.length},
        );
        countUsage(
          'lookup.performed',
          attrs: {
            'source': 'search',
            'result': results.isEmpty ? 'miss' : 'hit',
          },
        );
        if (_autoCommitNextResult && results.isNotEmpty) {
          _autoCommitNextResult = false;
          _historyNotifier.addSearch(_lastQuery);
        }
        setState(() {
          _groupedResults = groupedResults;
          _resultsQuery = term;
          _isSearching = false;
        });
      }
    } catch (e, st) {
      logFailure('dictionary.search_failed', e, stackTrace: st);
      if (mounted && seq == _searchSeq) {
        setState(() {
          _groupedResults = const [];
          _resultsQuery = term;
          _isSearching = false;
        });
      }
    }
  }

  /// Runs the shown search again, after a setting, the dictionaries or the
  /// user's own definitions changed.
  void _searchAgain() {
    if (_lastQuery.isNotEmpty) _performSearch(_lastQuery);
  }

  void _navigateToWord(String word) {
    final route = namedRoute<void>(
      'dictionary_search',
      (_) =>
          DictionarySearchScreen(initialQuery: word, depth: widget.depth + 1),
    );
    // Low RAM mode keeps the trail of tapped words short: from depth 3 on,
    // the next word replaces the screen it was tapped on.
    if (ref.read(lowRamModeProvider) && widget.depth >= 3) {
      Navigator.of(context).pushReplacement(route);
    } else {
      Navigator.of(context).push(route);
    }
  }

  Future<List<_GroupedSearchResultData>> _buildGroupedResults(
    List<DictionaryEntryWithSource> results, {
    required DictionaryQueryService queryService,
  }) async {
    if (results.isEmpty) return const [];

    final groups = <(String, String), List<DictionaryEntryWithSource>>{};
    final groupOrder = <(String, String)>[];
    for (final result in results) {
      final key = (result.entry.expression, result.entry.reading);
      if (groups.containsKey(key)) {
        groups[key]!.add(result);
      } else {
        groups[key] = [result];
        groupOrder.add(key);
      }
    }

    // Pitch accents decorate the results; a failure there must not take
    // the definitions down with it.
    var pitchAccentsByExpression = const <String, List<PitchAccentResult>>{};
    try {
      pitchAccentsByExpression = await queryService.searchPitchAccentsBatch(
        groupOrder.map((key) => key.$1),
      );
    } catch (e, st) {
      logFailure('dictionary.pitch_accents_failed', e, stackTrace: st);
    }

    return [
      for (final key in groupOrder)
        _GroupedSearchResultData(
          entries: groups[key]!,
          pitchAccents: _filterPitchAccentsForGroup(
            groups[key]!.first.entry,
            pitchAccentsByExpression[key.$1] ?? const [],
          ),
        ),
    ];
  }

  List<PitchAccentResult> _filterPitchAccentsForGroup(
    DictionaryEntry primaryEntry,
    List<PitchAccentResult> allPitchAccents,
  ) {
    if (allPitchAccents.isEmpty) return const [];

    final filtered = allPitchAccents.where((pitch) {
      if (primaryEntry.reading.isNotEmpty &&
          pitch.reading == primaryEntry.reading) {
        return true;
      }
      if (pitch.reading == primaryEntry.expression) return true;
      if (pitch.reading.isEmpty) return true;
      return false;
    });

    final seen = <(String, int)>{};
    return filtered
        .where((pitch) => seen.add((pitch.reading, pitch.downstepPosition)))
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasDictionaries = ref.watch(dictionariesProvider);

    // Re-search when Roman letter filter changes
    ref.listen(filterRomanLettersProvider, (_, _) => _searchAgain());

    // Re-search when dictionaries are enabled/disabled/added/removed
    ref.listen(dictionariesProvider, (_, _) => _searchAgain());

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.navDictionary),
        actions: [
          IconButton(
            icon: const Icon(Icons.library_books_outlined),
            tooltip: context.l10n.commonManageDictionaries,
            onPressed: () {
              Navigator.of(context).push(
                namedRoute(
                  'dictionary_manager',
                  (_) => const DictionaryManagerScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _controller,
              focusNode: _searchFocusNode,
              autofocus: false,
              // Touch taps outside a field don't unfocus it on mobile by
              // default, and iOS's search keyboard has no dismiss key.
              onTapOutside: (_) => _searchFocusNode.unfocus(),
              decoration: InputDecoration(
                hintText: context.l10n.dictionarySearchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RadicalPickerButton(
                      onPressed: () => _openKanjiInput(KanjiInput.radicals),
                    ),
                    HandwritingPadButton(
                      onPressed: () => _openKanjiInput(KanjiInput.handwriting),
                    ),
                    if (_controller.text.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.clear),
                        tooltip: context.l10n.commonClearSearch,
                        onPressed: _clearSearch,
                      ),
                  ],
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest.withAlpha(
                  120,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              onChanged: _onSearchChanged,
              onSubmitted: (value) async {
                _debounce?.cancel();
                final trimmed = value.trim();
                if (trimmed.isEmpty) return;
                // If a search is pending or in-flight, run it now and wait so
                // _commitToHistory sees fresh results.
                if (_isSearching || trimmed != _lastQuery) {
                  await _performSearch(trimmed);
                }
                _commitToHistory();
              },
              textInputAction: TextInputAction.search,
            ),
          ),

          // Results area
          Expanded(
            child: hasDictionaries.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: LoadFailedText(
                  err,
                  event: 'dictionary.list_load_failed',
                ),
              ),
              data: (dictionaries) =>
                  switch (_lookupDictionaries(dictionaries)) {
                    LookupDictionaries.none => _buildNoDictionariesState(theme),
                    LookupDictionaries.allOff =>
                      _buildNoEnabledDictionariesState(theme),
                    LookupDictionaries.ready => _buildResultsArea(theme),
                  },
            ),
          ),
        ],
      ),
    );
  }

  /// What [dictionaries] allow. The list alone settles it unless every one
  /// that is on only ranks words, which takes a database query. A search
  /// under way or with words on screen needs no answer, so it never waits on
  /// that query: only an idle screen, an empty result or a list with every
  /// dictionary off asks.
  LookupDictionaries _lookupDictionaries(List<DictionaryMeta> dictionaries) {
    if (dictionaries.isEmpty) return LookupDictionaries.none;
    final fromList = dictionaries.any((d) => d.isEnabled)
        ? LookupDictionaries.ready
        : LookupDictionaries.allOff;
    final searchMayFindWords =
        _controller.text.trim().isNotEmpty &&
        (_isSearching || (_groupedResults?.isNotEmpty ?? true));
    if (fromList == LookupDictionaries.ready && searchMayFindWords) {
      return fromList;
    }
    return ref.watch(lookupDictionariesProvider).value ?? fromList;
  }

  Widget _buildNoDictionariesState(ThemeData theme) {
    final l10n = context.l10n;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.book_outlined,
              size: 64,
              color: theme.colorScheme.onSurfaceVariant.withAlpha(100),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.dictionaryNoDictionariesTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.dictionaryNoDictionariesSubtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton.icon(
                  onPressed: _installStarterPack,
                  icon: const Icon(Icons.download_outlined),
                  label: Text(l10n.dictionaryRecommendedStarterPack),
                ),
                OutlinedButton.icon(
                  onPressed: _openDictionaryManager,
                  icon: const Icon(Icons.library_books_outlined),
                  label: Text(l10n.commonManageDictionaries),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoEnabledDictionariesState(ThemeData theme) {
    final l10n = context.l10n;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.visibility_off_outlined,
              size: 64,
              color: theme.colorScheme.onSurfaceVariant.withAlpha(100),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.dictionaryNoEnabledTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.dictionaryNoEnabledSubtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton.icon(
                  onPressed: _openDictionaryManager,
                  icon: const Icon(Icons.toggle_on_outlined),
                  label: Text(l10n.dictionaryEnableDictionaries),
                ),
                OutlinedButton.icon(
                  onPressed: _installStarterPack,
                  icon: const Icon(Icons.download_outlined),
                  label: Text(l10n.dictionaryStarterPack),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsArea(ThemeData theme) {
    if (_controller.text.trim().isEmpty) {
      return _buildEmptySearchState(theme);
    }

    if (_isSearching && _groupedResults == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final groupedResults = _groupedResults;
    final addDefinition = AddUserDefinitionButton(
      term: _controller.text.trim(),
      results: (groupedResults ?? const []).expand((group) => group.entries),
      onAdded: _searchAgain,
    );
    if (groupedResults == null || groupedResults.isEmpty) {
      if (_isSearching) {
        return const Center(child: CircularProgressIndicator());
      }
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.l10n.dictionaryNoResultsFound,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            addDefinition,
          ],
        ),
      );
    }

    final fontSize = ref.watch(lookupFontSizeProvider);
    final query = _lastQuery;
    final isSingleKanji = query.length == 1 && isKanji(query.codeUnitAt(0));
    final slivers = <Widget>[
      if (isSingleKanji) ...[
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Center(child: KanjiStrokeOrder(kanji: query)),
          ),
        ),
        if (groupedResults.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Divider(
                height: 1,
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
              ),
            ),
          ),
      ],
      for (var index = 0; index < groupedResults.length; index++) ...[
        SliverMainAxisGroup(
          key: ValueKey((
            groupedResults[index].entries.first.entry.expression,
            groupedResults[index].entries.first.entry.reading,
          )),
          slivers: [
            PinnedHeaderSliver(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  border: Border(
                    bottom: BorderSide(
                      color: theme.colorScheme.outlineVariant.withValues(
                        alpha: 0.5,
                      ),
                      width: 0.5,
                    ),
                  ),
                ),
                child: GroupedDictionaryEntryHeader(
                  entries: groupedResults[index].entries,
                  pitchAccents: groupedResults[index].pitchAccents,
                  fontSize: fontSize,
                  onWordTap: _navigateToWord,
                ),
              ),
            ),
            GroupedDictionaryEntryBody(
              entries: groupedResults[index].entries,
              pitchAccents: groupedResults[index].pitchAccents,
              fontSize: fontSize,
              onWordTap: _navigateToWord,
              sliver: true,
              onUserDefinitionChanged: _searchAgain,
            ),
          ],
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Divider(
              height: 1,
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
            ),
          ),
        ),
      ],
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Center(child: addDefinition),
        ),
      ),
      SliverToBoxAdapter(
        child: SizedBox(height: 16 + glassTabBarInset(context)),
      ),
    ];

    return CustomScrollView(key: ValueKey(_resultsQuery), slivers: slivers);
  }

  Widget _buildEmptySearchState(ThemeData theme) {
    final l10n = context.l10n;
    final history = ref.watch(searchHistoryProvider);

    if (history.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.translate,
                size: 64,
                color: theme.colorScheme.onSurfaceVariant.withAlpha(80),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.dictionarySearchForAWord,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.dictionarySearchForAWordSubtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
          child: Row(
            children: [
              Text(
                l10n.dictionaryRecent,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () {
                  ref.read(searchHistoryProvider.notifier).clearAll();
                },
                child: Text(l10n.commonClearAll),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: history.length,
            itemBuilder: (context, index) {
              final term = history[index];
              return ListTile(
                leading: Icon(
                  Icons.history,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                title: Text(term),
                trailing: IconButton(
                  tooltip: context.l10n.commonRemove,
                  icon: Icon(
                    Icons.close,
                    size: 18,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  onPressed: () {
                    ref.read(searchHistoryProvider.notifier).removeSearch(term);
                  },
                ),
                onTap: () {
                  _controller.text = term;
                  _controller.selection = TextSelection.fromPosition(
                    TextPosition(offset: term.length),
                  );
                  _performSearch(term);
                  // Re-promote the tapped term to the top of the MRU list.
                  _historyNotifier.addSearch(term);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  void _openDictionaryManager() {
    Navigator.of(context).push(
      namedRoute('dictionary_manager', (_) => const DictionaryManagerScreen()),
    );
  }

  /// One tap starts the starter pack; Downloads shows its progress.
  void _installStarterPack() {
    unawaited(installStarterPack(context));
    _openDownloads();
  }

  void _openDownloads() {
    Navigator.of(
      context,
    ).push(namedRoute('downloads', (_) => const DownloadsScreen()));
  }
}

class _GroupedSearchResultData {
  const _GroupedSearchResultData({
    required this.entries,
    required this.pitchAccents,
  });

  final List<DictionaryEntryWithSource> entries;
  final List<PitchAccentResult> pitchAccents;
}
