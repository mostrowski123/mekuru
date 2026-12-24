import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/features/dictionary/data/services/dictionary_query_service.dart';
import 'package:mekuru/features/dictionary/presentation/providers/dictionary_providers.dart';
import 'package:mekuru/features/dictionary/presentation/screens/dictionary_search_screen.dart';
import 'package:mekuru/features/dictionary/presentation/widgets/kanji_input.dart';
import 'package:mekuru/features/dictionary/presentation/widgets/user_definition_dialog.dart';
import 'package:mekuru/features/reader/data/services/deinflection.dart';
import 'package:mekuru/features/reader/data/services/gemma_translation.dart';
import 'package:mekuru/features/reader/presentation/widgets/sentence_translation_view.dart';
import 'package:mekuru/features/settings/presentation/providers/app_settings_providers.dart';
import 'package:mekuru/features/settings/presentation/widgets/starter_pack_card.dart';
import 'package:mekuru/features/vocabulary/presentation/providers/lookup_history_providers.dart';
import 'package:mekuru/l10n/l10n.dart';
import 'package:mekuru/shared/theme/app_theme.dart';
import 'package:mekuru/shared/widgets/grouped_dictionary_entry_card.dart';
import 'package:mekuru/shared/utils/app_routes.dart';
import 'package:mekuru/shared/utils/text_insert.dart';

class LookupSheet extends ConsumerStatefulWidget {
  const LookupSheet({
    super.key,
    required this.selectedText,
    this.surfaceForm,
    this.sentenceContext,
    this.saveSource = 'other',
    this.initialEditedText,
    this.showAtTop = false,
    this.editable = false,
    this.transparent = false,
    this.onTermSubmitted,
    this.onEditingStarted,
    this.onEditingEnded,
    this.onLookupResolved,
    this.onWordSaved,
    this.recordInHistory = true,
  });

  /// The dictionary/base form to look up (primary search term).
  final String selectedText;

  /// The surface form as it appears in the text (fallback search term).
  final String? surfaceForm;

  /// The sentence around the tapped word, shown and translated on the
  /// Sentence tab.
  final String? sentenceContext;

  /// Surface this sheet was opened from, recorded on the word event when a
  /// word is saved (`'epub'`, `'manga'`, or `'other'`).
  final String saveSource;

  /// Optional persisted manual lookup text to restore when reopening the sheet.
  final String? initialEditedText;

  /// When true, render as a top-aligned card instead of a draggable bottom sheet.
  final bool showAtTop;

  /// When true, the word header can be tapped to edit and re-search, and
  /// the sentence on the Sentence tab can be corrected before translating.
  final bool editable;

  /// When true, the sheet is see-through with a visible border. At the top it
  /// paints that itself; at the bottom whoever opens the sheet passes it.
  final bool transparent;

  /// Called after the user submits a new lookup term.
  final ValueChanged<String>? onTermSubmitted;

  /// Called when the user starts editing the word header.
  final VoidCallback? onEditingStarted;

  /// Called when the user finishes editing the word header.
  final VoidCallback? onEditingEnded;

  /// Called once when the initial lookup completes, with whether any
  /// dictionary results were found.
  final ValueChanged<bool>? onLookupResolved;

  /// Called when a word is saved to vocabulary from this sheet.
  final VoidCallback? onWordSaved;

  /// Whether the word found joins the Vocabulary tab's lookup history. False
  /// when it is opened from there.
  final bool recordInHistory;

  @override
  ConsumerState<LookupSheet> createState() => _LookupSheetState();
}

class _LookupSheetState extends ConsumerState<LookupSheet>
    with SingleTickerProviderStateMixin {
  late Future<List<DictionaryEntryWithSource>> _searchResultsFuture;
  late Future<List<PitchAccentResult>> _pitchAccentsFuture;

  /// Dictionary (0) or Sentence (1). Every new word starts on Dictionary.
  late final TabController _tabController = TabController(
    length: 2,
    vsync: this,
  );

  /// The Sentence tab is built on its first visit, then kept like the
  /// results, so switching back and forth redoes nothing.
  bool _sentenceTabVisited = false;

  /// The user's correction of [LookupSheet.sentenceContext].
  String? _editedSentence;

  String? get _sentence {
    final sentence = (_editedSentence ?? widget.sentenceContext)?.trim();
    return sentence == null || sentence.isEmpty ? null : sentence;
  }

  bool _isEditing = false;
  late TextEditingController _editController;
  String? _editedText;

  /// While the word is edited, the radical picker or the draw pad can take
  /// the place of the results; null is the keyboard.
  KanjiInput? _kanjiInput;

  KanjiInput? get _shownInput => _isEditing ? _kanjiInput : null;

  /// Whether the last empty lookup found no dictionary that can answer one,
  /// which offers the starter pack instead of "no results".
  bool _noDictionaries = false;

  String? _normalizeEditedText(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    return trimmed;
  }

  /// Looks up the user's edit if there is one, else the tapped text.
  void _refreshLookupFutures() {
    final primarySearchTerm = _editedText ?? widget.selectedText;
    _searchResultsFuture = _search(primarySearchTerm, widget.surfaceForm);
    _pitchAccentsFuture = _searchPitchAccents(
      primarySearchTerm,
      widget.surfaceForm,
    );
  }

  @override
  void initState() {
    super.initState();
    _editController = TextEditingController();
    _editedText = _normalizeEditedText(widget.initialEditedText);
    _refreshLookupFutures();
    unawaited(_recordInHistory());

    final onLookupResolved = widget.onLookupResolved;
    if (onLookupResolved != null) {
      unawaited(
        _searchResultsFuture.then<void>(
          (results) => onLookupResolved(results.isNotEmpty),
          onError: (Object _) => onLookupResolved(false),
        ),
      );
    }
  }

  @override
  void didUpdateWidget(covariant LookupSheet oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.sentenceContext != widget.sentenceContext) {
      _editedSentence = null;
    }
    final lookupChanged =
        oldWidget.selectedText != widget.selectedText ||
        oldWidget.surfaceForm != widget.surfaceForm ||
        oldWidget.initialEditedText != widget.initialEditedText;
    if (!lookupChanged) return;

    _tabController.index = 0;
    _sentenceTabVisited = false;
    _isEditing = false;
    _editedText = _normalizeEditedText(widget.initialEditedText);
    _refreshLookupFutures();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _editController.dispose();
    super.dispose();
  }

  void _navigateToWord(String word) {
    Navigator.of(context).push(
      namedRoute(
        'dictionary_search',
        (_) => DictionarySearchScreen(initialQuery: word, depth: 1),
      ),
    );
  }

  /// Search by dictionary form, surface form, and all deinflected candidates.
  /// Only an empty result then asks whether any dictionary can answer, so a
  /// lookup that finds words never waits on that question; the answer is
  /// kept until the dictionaries change. A failure is logged here, once per
  /// lookup, and the sheet says only that the search failed.
  Future<List<DictionaryEntryWithSource>> _search(
    String primary, [
    String? secondary,
  ]) async {
    try {
      final queryService = ref.read(dictionaryQueryServiceProvider);
      final results = await queryService.searchLookupWithSource(
        primary,
        secondary,
      );
      _noDictionaries = false;
      if (results.isEmpty && mounted) {
        // A check that failed earlier, here or on the search screen, is
        // asked again: this search worked.
        if (ref.read(lookupDictionariesProvider).hasError) {
          ref.invalidate(lookupDictionariesProvider);
        }
        _noDictionaries =
            await ref.read(lookupDictionariesProvider.future) ==
            LookupDictionaries.none;
      }
      return results;
    } catch (e) {
      logFailure('lookup.search_failed', e);
      // A failed check is not kept: the next lookup asks again.
      if (mounted) ref.invalidate(lookupDictionariesProvider);
      rethrow;
    }
  }

  /// Counts the lookup just started as one of the word it finds, whose entry
  /// comes first.
  Future<void> _recordInHistory() async {
    if (!widget.recordInHistory) return;
    final history = ref.read(lookupHistoryRepositoryProvider);
    final sentence = _sentence ?? '';
    final source = widget.saveSource;
    final List<DictionaryEntryWithSource> results;
    try {
      results = await _searchResultsFuture;
      if (results.isEmpty) return;
      // The write uses the one database connection the results' own queries
      // need, so it goes after them.
      await _pitchAccentsFuture;
    } catch (_) {
      return; // Shown and logged as the lookup's own failure.
    }
    await WidgetsBinding.instance.endOfFrame;
    await history.record(
      results.first.entry,
      sentenceContext: sentence,
      source: source,
    );
  }

  /// Search pitch accents for the given terms.
  Future<List<PitchAccentResult>> _searchPitchAccents(
    String primary, [
    String? secondary,
  ]) async {
    final queryService = ref.read(dictionaryQueryServiceProvider);
    final allTerms = <String>{primary};
    if (secondary != null) {
      allTerms.addAll(deinflect(secondary));
    }

    // One round-trip for every candidate; deinflection can hand back a
    // dozen of them for a stacked polite-progressive ending.
    final byTerm = await queryService.searchPitchAccentsBatch(allTerms);
    final allResults = <PitchAccentResult>[];
    final seenKeys = <(String, int)>{};
    for (final term in allTerms) {
      for (final r in byTerm[term] ?? const <PitchAccentResult>[]) {
        if (seenKeys.add((r.reading, r.downstepPosition))) {
          allResults.add(r);
        }
      }
    }
    return allResults;
  }

  /// Runs the lookup again after the user's own definitions changed.
  void _onUserDefinitionChanged() {
    if (mounted) setState(_refreshLookupFutures);
  }

  void _onEditSubmitted(String value) {
    final trimmedValue = value.trim();
    if (trimmedValue.isEmpty) {
      setState(() => _isEditing = false);
      widget.onEditingEnded?.call();
      return;
    }
    setState(() {
      _isEditing = false;
      _editedText = trimmedValue;
      _refreshLookupFutures();
    });
    unawaited(_recordInHistory());
    widget.onTermSubmitted?.call(trimmedValue);
    widget.onEditingEnded?.call();
  }

  void _openKanjiInput(KanjiInput input) {
    FocusScope.of(context).unfocus();
    setState(() => _kanjiInput = input);
  }

  @override
  Widget build(BuildContext context) {
    // Look the word up again when a dictionary lands while the starter pack
    // is offered, so installing it from this sheet resolves the word in place.
    ref.listen(dictionariesProvider, (_, _) {
      if (_noDictionaries) setState(_refreshLookupFutures);
    });
    if (widget.showAtTop) {
      return _buildTopSheet(context);
    }
    return _buildBottomSheet(context);
  }

  Widget _buildBottomSheet(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      minChildSize: 0.3,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        // Messages from inside the sheet appear on it. The app-wide messenger
        // would put them on the page's Scaffold, underneath this route.
        return ScaffoldMessenger(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            resizeToAvoidBottomInset: false,
            body: Column(
              children: [
                _buildDragHandle(context),
                _buildHeader(context),
                _buildTabsOrDivider(context),
                Expanded(child: _buildBody(context, scrollController)),
              ],
            ),
          ),
        );
      },
    );
  }

  /// The colour a modal bottom sheet gets from the theme; the top sheet takes
  /// it too.
  Color _sheetColor(ThemeData theme) =>
      theme.bottomSheetTheme.modalBackgroundColor ??
      theme.bottomSheetTheme.backgroundColor ??
      theme.colorScheme.surfaceContainerLow;

  /// The bottom sheet upside down: its colour runs on to the edge of the
  /// screen, under the status bar, and its content starts below the bar.
  Widget _buildTopSheet(BuildContext context) {
    // Size alone: the whole sheet would rebuild on every keyboard frame.
    final maxHeight = MediaQuery.sizeOf(context).height * 0.5;

    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: widget.transparent
            ? theme.colorScheme.surface.withAlpha(210)
            : _sheetColor(theme),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(
            widget.transparent ? 16 : AppTheme.sheetRadius,
          ),
        ),
        border: widget.transparent
            ? Border.all(color: theme.colorScheme.outlineVariant.withAlpha(180))
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(40),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              _buildHeader(context),
              _buildTabsOrDivider(context),
              Flexible(child: _buildBody(context, null)),
              _buildDragHandle(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDragHandle(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 12),
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.outlineVariant,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final displayText =
        _editedText ?? widget.surfaceForm ?? widget.selectedText;

    // Editing mode: show TextField
    if (widget.editable && _isEditing) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: TextField(
          controller: _editController,
          autofocus: true,
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
          decoration: InputDecoration(
            border: const UnderlineInputBorder(),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 4),
            suffixIcon: KanjiInputButtons(onOpen: _openKanjiInput),
          ),
          onSubmitted: _onEditSubmitted,
        ),
      );
    }

    // Display mode: show tappable text (if editable)
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: GestureDetector(
        onTap: widget.editable
            ? () {
                setState(() {
                  _isEditing = true;
                  _kanjiInput = null;
                  _editController.text = displayText;
                  _editController.selection = TextSelection(
                    baseOffset: 0,
                    extentOffset: displayText.length,
                  );
                });
                widget.onEditingStarted?.call();
              }
            : null,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                displayText,
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
            ),
            if (widget.editable) ...[
              const SizedBox(width: 6),
              Icon(
                Icons.edit_outlined,
                size: 16,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ],
          ],
        ),
      ),
    );
  }

  bool get _showSentenceTab =>
      _sentence != null &&
      ref.watch(sentenceTranslationModeProvider) !=
          SentenceTranslationMode.off &&
      !ref.watch(lowRamModeProvider);

  Widget _buildTabsOrDivider(BuildContext context) {
    if (!_showSentenceTab || _shownInput != null) {
      return const Divider(height: 1);
    }
    final l10n = context.l10n;
    return TabBar.secondary(
      controller: _tabController,
      onTap: (index) => setState(() => _sentenceTabVisited |= index == 1),
      tabs: [
        Tab(text: l10n.lookupTabDictionary),
        Tab(text: l10n.lookupTabSentence),
      ],
    );
  }

  /// Both tabs stay built once visited, so switching keeps the results, the
  /// translation and an edit in progress. The bottom sheet's controller can
  /// drive only one scrollable: the tab on screen gets it.
  Widget _buildBody(BuildContext context, ScrollController? scrollController) {
    if (_shownInput case final input?) {
      return input.build(
        from: 'lookup',
        onPicked: (kanji) => insertAtCursor(_editController, kanji),
        onDone: () => _onEditSubmitted(_editController.text),
        scrollController: scrollController,
      );
    }
    final sentence = _sentence;
    final onSentence = _showSentenceTab && _tabController.index == 1;
    return Stack(
      children: [
        Offstage(
          offstage: onSentence,
          child: _buildResultsList(
            context,
            onSentence ? null : scrollController,
            primary: onSentence ? false : null,
          ),
        ),
        if (sentence != null && _showSentenceTab && _sentenceTabVisited)
          Offstage(
            offstage: !onSentence,
            child: SentenceTranslationView(
              sentence: sentence,
              word: widget.surfaceForm ?? widget.selectedText,
              fontSize: ref.watch(lookupFontSizeProvider),
              hidden:
                  ref.watch(sentenceTranslationModeProvider) ==
                  SentenceTranslationMode.hidden,
              source: widget.saveSource,
              highQuality:
                  ref.watch(translationModelProvider) ==
                      TranslationModelChoice.high &&
                  GemmaTranslation.supported,
              onSentenceEdited: widget.editable
                  ? (value) => setState(() => _editedSentence = value)
                  : null,
              onEditingStarted: widget.onEditingStarted,
              onEditingEnded: widget.onEditingEnded,
              scrollController: onSentence ? scrollController : null,
              shrinkWrap: widget.showAtTop,
            ),
          ),
      ],
    );
  }

  Widget _buildResultsList(
    BuildContext context,
    ScrollController? scrollController, {
    bool? primary,
  }) {
    final fontSize = ref.watch(lookupFontSizeProvider);

    return FutureBuilder<List<DictionaryEntryWithSource>>(
      future: _searchResultsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text(context.l10n.commonSearchFailed));
        }
        final results = snapshot.data ?? [];
        final addDefinition = AddUserDefinitionButton(
          term: _editedText ?? widget.selectedText,
          results: results,
          onAdded: _onUserDefinitionChanged,
        );
        if (results.isEmpty && _noDictionaries) {
          return SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.dictionaryNoDictionariesTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                const StarterPackCard(),
              ],
            ),
          );
        }
        if (results.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(context.l10n.dictionaryNoResultsFound),
                const SizedBox(height: 8),
                addDefinition,
              ],
            ),
          );
        }

        // Group results by (expression, reading).
        final groups = _groupResults(results);

        // A pinned header covers the definitions scrolling under it, so it
        // is painted opaque in the colour of the sheet behind it.
        final theme = Theme.of(context);
        final headerColor = widget.transparent
            ? theme.colorScheme.surface
            : _sheetColor(theme);

        return FutureBuilder<List<PitchAccentResult>>(
          future: _pitchAccentsFuture,
          builder: (context, pitchSnapshot) {
            final allPitchAccents = pitchSnapshot.data ?? [];
            final groupPitchAccents = [
              for (final group in groups)
                _filterPitchAccents(allPitchAccents, group.first.entry),
            ];

            return CustomScrollView(
              controller: scrollController,
              primary: primary,
              shrinkWrap: widget.showAtTop,
              slivers: [
                for (var index = 0; index < groups.length; index++) ...[
                  SliverMainAxisGroup(
                    key: ValueKey((
                      groups[index].first.entry.expression,
                      groups[index].first.entry.reading,
                    )),
                    slivers: [
                      PinnedHeaderSliver(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: headerColor,
                            border: Border(
                              bottom: BorderSide(
                                color: theme.colorScheme.outlineVariant
                                    .withValues(alpha: 0.5),
                                width: 0.5,
                              ),
                            ),
                          ),
                          child: GroupedDictionaryEntryHeader(
                            entries: groups[index],
                            pitchAccents: groupPitchAccents[index],
                            fontSize: fontSize,
                            sentenceContext: _sentence,
                            saveSource: widget.saveSource,
                            onWordTap: _navigateToWord,
                            onWordSaved: widget.onWordSaved,
                          ),
                        ),
                      ),
                      GroupedDictionaryEntryBody(
                        entries: groups[index],
                        pitchAccents: groupPitchAccents[index],
                        fontSize: fontSize,
                        onWordTap: _navigateToWord,
                        sliver: true,
                        onUserDefinitionChanged: _onUserDefinitionChanged,
                      ),
                    ],
                  ),
                  const SliverToBoxAdapter(child: Divider(height: 1)),
                ],
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Center(child: addDefinition),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// Group a flat list of results by (expression, reading), preserving
  /// the within-group order (dictionary sort order from SQL).
  List<List<DictionaryEntryWithSource>> _groupResults(
    List<DictionaryEntryWithSource> results,
  ) {
    final groups = <(String, String), List<DictionaryEntryWithSource>>{};
    final groupOrder = <(String, String)>[];

    for (final r in results) {
      final key = (r.entry.expression, r.entry.reading);
      if (groups.containsKey(key)) {
        groups[key]!.add(r);
      } else {
        groups[key] = [r];
        groupOrder.add(key);
      }
    }

    return [for (final key in groupOrder) groups[key]!];
  }

  /// Filter pitch accents to match this entry's reading or expression.
  List<PitchAccentResult> _filterPitchAccents(
    List<PitchAccentResult> allPitchAccents,
    DictionaryEntry entry,
  ) {
    if (allPitchAccents.isEmpty) return [];

    final filtered = allPitchAccents.where((p) {
      if (entry.reading.isNotEmpty && p.reading == entry.reading) return true;
      if (p.reading == entry.expression) return true;
      if (p.reading.isEmpty) return true;
      return false;
    });

    final seen = <(String, int)>{};
    return filtered
        .where((p) => seen.add((p.reading, p.downstepPosition)))
        .toList();
  }
}
