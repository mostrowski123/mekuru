// ignore_for_file: unawaited_futures
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/core/platform/file_pick.dart';
import 'package:mekuru/features/dictionary/data/services/glossary_parser.dart';
import 'package:mekuru/features/dictionary/presentation/screens/dictionary_search_screen.dart';
import 'package:mekuru/features/settings/presentation/screens/downloads_screen.dart';
import 'package:mekuru/features/vocabulary/presentation/providers/lookup_history_providers.dart';
import 'package:mekuru/features/vocabulary/presentation/providers/vocabulary_providers.dart';
import 'package:mekuru/features/vocabulary/presentation/utils/vocabulary_search.dart';
import 'package:mekuru/features/vocabulary/presentation/widgets/lookup_history_tab.dart';
import 'package:mekuru/features/vocabulary/presentation/widgets/vocabulary_list_parts.dart';
import 'package:mekuru/l10n/l10n.dart';
import 'package:mekuru/shared/utils/app_routes.dart';
import 'package:mekuru/shared/widgets/load_failed_text.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

class VocabularyScreen extends ConsumerStatefulWidget {
  const VocabularyScreen({super.key});

  @override
  ConsumerState<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends ConsumerState<VocabularyScreen>
    with SingleTickerProviderStateMixin {
  static const _savedTab = 0;
  static const _historyTab = 1;

  late final _tabs = TabController(length: 2, vsync: this)
    ..addListener(() => setState(() {}));

  /// The user picked a tab, so none is picked for them any more.
  bool _tabChosen = false;
  bool _isSelectionMode = false;
  final Set<int> _selectedIds = {};
  late final TextEditingController _searchController;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _tabs.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _enterSelectionMode() {
    setState(() {
      _isSelectionMode = true;
      _selectedIds.clear();
    });
  }

  void _exitSelectionMode() {
    setState(() {
      _isSelectionMode = false;
      _selectedIds.clear();
    });
  }

  void _toggleSelection(int id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _selectAll(List<SavedWord> words) {
    setState(() {
      _selectedIds.addAll(words.map((w) => w.id));
    });
  }

  void _deselectAll() {
    setState(() {
      _selectedIds.clear();
    });
  }

  Future<void> _exportSelected() async {
    if (_selectedIds.isEmpty) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      switch (await ref.read(exportVocabularyProvider)(
        selectedIds: _selectedIds,
      )) {
        case FileDialogDone():
          if (mounted) _exitSelectionMode();
          messenger.showSnackBar(
            SnackBar(content: Text(l10n.vocabularyCsvExported)),
          );
        case FileDialogFailed(:final failure):
          messenger.showSnackBar(
            SnackBar(content: Text(failure.message(l10n))),
          );
        case FileDialogCancelled(): // Keep the selection.
      }
    } catch (e, st) {
      Sentry.captureException(e, stackTrace: st);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.commonExportFailed(format: 'CSV'))),
      );
    }
  }

  void _setSearchQuery(String value) {
    setState(() {
      _searchQuery = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final wordsAsync = ref.watch(vocabularyListProvider);
    final visibleWords = wordsAsync.maybeWhen(
      data: (words) => filterVocabularyWords(words, _searchQuery),
      orElse: () => const <SavedWord>[],
    );
    // A user who saved nothing gets the tab with something in it. Watched,
    // not listened to: a listener keeps the queries running under a reader.
    final hasHistory = ref.watch(hasLookupHistoryProvider).value ?? false;
    if (!_tabChosen && hasHistory && (wordsAsync.value?.isEmpty ?? false)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_tabChosen) _tabs.index = _historyTab;
      });
    }

    return Scaffold(
      appBar: _isSelectionMode
          ? _buildSelectionAppBar(visibleWords)
          : _buildNormalAppBar(),
      body: TabBarView(
        controller: _tabs,
        // A sideways swipe deletes a word.
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _buildSavedWords(wordsAsync, visibleWords),
          const LookupHistoryTab(),
        ],
      ),
    );
  }

  /// The saved words, of which [visibleWords] match the search.
  Widget _buildSavedWords(
    AsyncValue<List<SavedWord>> wordsAsync,
    List<SavedWord> visibleWords,
  ) => wordsAsync.when(
    loading: () => const Center(child: CircularProgressIndicator()),
    error: (err, _) => Center(
      child: LoadFailedText(err, event: 'vocabulary.list_load_failed'),
    ),
    data: (words) => words.isEmpty
        ? _buildEmptyState(context)
        : SearchableWordList(
            controller: _searchController,
            hint: context.l10n.vocabularySearchSavedWordsHint,
            onSearch: _setSearchQuery,
            words: visibleWords,
            rowBuilder: (word) => _VocabularyItem(
              word: word,
              isSelectionMode: _isSelectionMode,
              isSelected: _selectedIds.contains(word.id),
              onToggleSelection: () => _toggleSelection(word.id),
            ),
          ),
  );
  AppBar _buildNormalAppBar() {
    final l10n = context.l10n;
    return AppBar(
      title: Text(l10n.navVocabulary),
      actions: [
        if (_tabs.index == _savedTab)
          IconButton(
            icon: const Icon(Icons.save_alt),
            tooltip: l10n.vocabularyExportCsvTooltip,
            onPressed: _enterSelectionMode,
          )
        else
          const LookupHistoryActions(),
      ],
      bottom: TabBar(
        controller: _tabs,
        onTap: (_) => _tabChosen = true,
        tabs: [
          Tab(text: l10n.vocabularyTabSaved),
          Tab(text: l10n.vocabularyTabLookedUp),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final l10n = context.l10n;
    return VocabularyMessage(
      icon: Icons.bookmark_outline,
      title: l10n.vocabularyEmptyTitle,
      subtitle: l10n.vocabularyEmptySubtitle,
      actions: [
        FilledButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              namedRoute(
                'dictionary_search',
                (_) => const DictionarySearchScreen(),
              ),
            );
          },
          icon: const Icon(Icons.search),
          label: Text(l10n.commonOpenDictionary),
        ),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.of(
              context,
            ).push(namedRoute('downloads', (_) => const DownloadsScreen()));
          },
          icon: const Icon(Icons.download_outlined),
          label: Text(l10n.libraryGetDictionaries),
        ),
      ],
    );
  }

  AppBar _buildSelectionAppBar(List<SavedWord> visibleWords) {
    final l10n = context.l10n;
    final allSelected =
        visibleWords.isNotEmpty &&
        visibleWords.every((word) => _selectedIds.contains(word.id));

    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.close),
        tooltip: l10n.commonClose,
        onPressed: _exitSelectionMode,
      ),
      title: Text(l10n.vocabularySelectedCount(count: _selectedIds.length)),
      actions: [
        IconButton(
          icon: Icon(allSelected ? Icons.deselect : Icons.select_all),
          tooltip: allSelected
              ? l10n.vocabularyDeselectAllTooltip
              : l10n.vocabularySelectAllTooltip,
          onPressed: () {
            if (allSelected) {
              _deselectAll();
            } else {
              _selectAll(visibleWords);
            }
          },
        ),
        IconButton(
          icon: const Icon(Icons.save_alt),
          tooltip: l10n.vocabularyExportSelectedTooltip,
          onPressed: _selectedIds.isEmpty ? null : _exportSelected,
        ),
      ],
    );
  }
}

class _VocabularyItem extends ConsumerWidget {
  const _VocabularyItem({
    required this.word,
    required this.isSelectionMode,
    required this.isSelected,
    required this.onToggleSelection,
  });

  final SavedWord word;
  final bool isSelectionMode;
  final bool isSelected;
  final VoidCallback onToggleSelection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final definitions = GlossaryParser.parse(word.glossaries);

    // A definition can span lines (senses, a note before the glosses); the
    // one-line preview shows them all, as "a; b; c".
    final firstDefinition = definitions.isNotEmpty
        ? GlossaryParser.oneLine(definitions.first)
        : l10n.vocabularyNoDefinition;

    final tile = ExpansionTile(
      leading: isSelectionMode
          ? Checkbox(value: isSelected, onChanged: (_) => onToggleSelection())
          : null,
      title: Text(word.expression),
      subtitle: Text(
        wordPreview(
          expression: word.expression,
          reading: word.reading,
          definition: firstDefinition,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // In full: the preview is cut to one line.
              for (final definition in definitions)
                Text(definitions.length > 1 ? '- $definition' : definition),
              const SizedBox(height: 8),
              if (word.sentenceContext.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.vocabularyContextLabel,
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(word.sentenceContext),
                    ],
                  ),
                ),
              const SizedBox(height: 4),
              Text(
                l10n.vocabularyAddedOn(date: vocabularyDate(word.dateAdded)),
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.right,
              ),
            ],
          ),
        ),
      ],
    );

    if (isSelectionMode) {
      return InkWell(onTap: onToggleSelection, child: tile);
    }

    return SwipeToDeleteWord(
      key: Key('vocab_${word.id}'),
      expression: word.expression,
      onDelete: () async {
        final repository = ref.read(vocabularyRepositoryProvider);
        await repository.deleteWord(word.id);
        return () => repository.restoreWord(word);
      },
      child: tile,
    );
  }
}
