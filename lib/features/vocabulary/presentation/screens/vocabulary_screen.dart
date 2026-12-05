// ignore_for_file: unawaited_futures
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/core/platform/file_pick.dart';
import 'package:mekuru/features/dictionary/data/services/glossary_parser.dart';
import 'package:mekuru/features/dictionary/presentation/screens/dictionary_search_screen.dart';
import 'package:mekuru/features/settings/presentation/screens/downloads_screen.dart';
import 'package:mekuru/features/vocabulary/presentation/providers/vocabulary_providers.dart';
import 'package:mekuru/features/vocabulary/presentation/utils/vocabulary_search.dart';
import 'package:mekuru/l10n/l10n.dart';
import 'package:mekuru/shared/utils/app_routes.dart';
import 'package:mekuru/shared/widgets/load_failed_text.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

class VocabularyScreen extends ConsumerStatefulWidget {
  const VocabularyScreen({super.key});

  @override
  ConsumerState<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends ConsumerState<VocabularyScreen> {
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
    final l10n = context.l10n;
    final wordsAsync = ref.watch(vocabularyListProvider);
    final visibleWords = wordsAsync.maybeWhen(
      data: (words) => filterVocabularyWords(words, _searchQuery),
      orElse: () => const <SavedWord>[],
    );

    return Scaffold(
      appBar: _isSelectionMode
          ? _buildSelectionAppBar(visibleWords)
          : _buildNormalAppBar(),
      body: wordsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: LoadFailedText(err, event: 'vocabulary.list_load_failed'),
        ),
        data: (words) {
          if (words.isEmpty) {
            return _buildEmptyState(context);
          }
          final filteredWords = filterVocabularyWords(words, _searchQuery);
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onTapOutside: (_) =>
                      FocusManager.instance.primaryFocus?.unfocus(),
                  decoration: InputDecoration(
                    hintText: l10n.vocabularySearchSavedWordsHint,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            tooltip: l10n.commonClearSearch,
                            onPressed: () {
                              _searchController.clear();
                              _setSearchQuery('');
                            },
                          ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    filled: true,
                  ),
                  onChanged: _setSearchQuery,
                ),
              ),
              Expanded(
                child: filteredWords.isEmpty
                    ? _buildNoMatchesState(context)
                    : ListView.separated(
                        itemCount: filteredWords.length,
                        separatorBuilder: (context, index) =>
                            const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final word = filteredWords[index];
                          return _VocabularyItem(
                            word: word,
                            isSelectionMode: _isSelectionMode,
                            isSelected: _selectedIds.contains(word.id),
                            onToggleSelection: () => _toggleSelection(word.id),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  AppBar _buildNormalAppBar() {
    return AppBar(
      title: Text(context.l10n.navVocabulary),
      actions: [
        IconButton(
          icon: const Icon(Icons.save_alt),
          tooltip: context.l10n.vocabularyExportCsvTooltip,
          onPressed: _enterSelectionMode,
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bookmark_outline,
              size: 64,
              color: theme.colorScheme.onSurfaceVariant.withAlpha(100),
            ),
            const SizedBox(height: 16),
            Text(l10n.vocabularyEmptyTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              l10n.vocabularyEmptySubtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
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
                    Navigator.of(context).push(
                      namedRoute('downloads', (_) => const DownloadsScreen()),
                    );
                  },
                  icon: const Icon(Icons.download_outlined),
                  label: Text(l10n.libraryGetDictionaries),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoMatchesState(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_outlined,
              size: 48,
              color: theme.colorScheme.onSurfaceVariant.withAlpha(110),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.vocabularyNoMatches(query: _searchQuery),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.vocabularyNoMatchesSubtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () {
                _searchController.clear();
                _setSearchQuery('');
              },
              child: Text(l10n.commonClearSearch),
            ),
          ],
        ),
      ),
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
        word.reading.isNotEmpty && word.reading != word.expression
            ? '${word.reading} - $firstDefinition'
            : firstDefinition,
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
                l10n.vocabularyAddedOn(date: _formatDate(word.dateAdded)),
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

    return Dismissible(
      key: Key('vocab_${word.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) async {
        final repository = ref.read(vocabularyRepositoryProvider);
        await repository.deleteWord(word.id);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            SnackBar(
              content: Text(
                l10n.vocabularyDeletedWord(expression: word.expression),
              ),
              action: SnackBarAction(
                label: l10n.commonUndo,
                onPressed: () async {
                  await repository.restoreWord(word);
                },
              ),
            ),
          );
      },
      child: tile,
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
