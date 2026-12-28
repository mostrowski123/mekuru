import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/features/dictionary/presentation/providers/dictionary_providers.dart';
import 'package:mekuru/features/reader/presentation/widgets/lookup_sheet.dart';
import 'package:mekuru/features/vocabulary/data/repositories/lookup_history_repository.dart';
import 'package:mekuru/features/vocabulary/presentation/providers/lookup_history_providers.dart';
import 'package:mekuru/features/vocabulary/presentation/providers/vocabulary_providers.dart';
import 'package:mekuru/features/vocabulary/presentation/widgets/vocabulary_list_parts.dart';
import 'package:mekuru/l10n/l10n.dart';
import 'package:mekuru/shared/widgets/app_sheet.dart';
import 'package:mekuru/shared/widgets/load_failed_text.dart';

/// The words looked up while reading: tap one to open it again, or save it
/// from its row.
class LookupHistoryTab extends ConsumerStatefulWidget {
  const LookupHistoryTab({super.key});

  @override
  ConsumerState<LookupHistoryTab> createState() => _LookupHistoryTabState();
}

class _LookupHistoryTabState extends ConsumerState<LookupHistoryTab> {
  /// Made in [initState]: an empty history never shows the search field, and
  /// [dispose] can't read a provider.
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(lookupHistoryFilterProvider).query,
    );
    logUsage('vocabulary.history_opened');
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _search(String query) => ref
      .read(lookupHistoryFilterProvider.notifier)
      .update((filter) => (query: query, sort: filter.sort));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final query = ref.watch(lookupHistoryFilterProvider).query;
    final saved = {
      for (final word
          in ref.watch(vocabularyListProvider).value ?? const <SavedWord>[])
        (word.expression, word.reading),
    };
    return ref
        .watch(lookupHistoryProvider)
        .when(
          // A new search or order keeps the rows until its own arrive.
          skipLoadingOnReload: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: LoadFailedText(
              error,
              event: 'vocabulary.history_load_failed',
            ),
          ),
          data: (words) => words.isEmpty && query.trim().isEmpty
              ? VocabularyMessage(
                  icon: Icons.history,
                  title: l10n.vocabularyHistoryEmptyTitle,
                  subtitle: l10n.vocabularyHistoryEmptySubtitle,
                )
              : SearchableWordList(
                  controller: _searchController,
                  hint: l10n.vocabularySearchLookedUpHint,
                  onSearch: _search,
                  words: words,
                  rowBuilder: (word) => _LookedUpWordRow(
                    word: word,
                    isSaved: saved.contains((word.expression, word.reading)),
                  ),
                ),
        );
  }
}

/// The app bar's buttons while the history shows: its order, and Clear. None
/// while it has no words.
class LookupHistoryActions extends ConsumerWidget {
  const LookupHistoryActions({super.key});

  Future<void> _confirmClear(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final repository = ref.read(lookupHistoryRepositoryProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.vocabularyClearHistory),
        content: Text(l10n.vocabularyClearHistoryBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.commonClear),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await repository.clear();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (!(ref.watch(hasLookupHistoryProvider).value ?? false)) {
      return const SizedBox.shrink();
    }
    final sort = ref.watch(lookupHistoryFilterProvider).sort;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        PopupMenuButton<LookupHistorySort>(
          icon: const Icon(Icons.sort),
          tooltip: l10n.librarySortBy,
          initialValue: sort,
          onSelected: (sort) => ref
              .read(lookupHistoryFilterProvider.notifier)
              .update((filter) => (query: filter.query, sort: sort)),
          itemBuilder: (_) => [
            for (final option in LookupHistorySort.values)
              CheckedPopupMenuItem(
                value: option,
                checked: option == sort,
                child: Text(switch (option) {
                  LookupHistorySort.recent => l10n.dictionaryRecent,
                  LookupHistorySort.mostLookedUp =>
                    l10n.vocabularySortMostLookedUp,
                }),
              ),
          ],
        ),
        IconButton(
          icon: const Icon(Icons.delete_sweep_outlined),
          tooltip: l10n.vocabularyClearHistory,
          onPressed: () => _confirmClear(context, ref),
        ),
      ],
    );
  }
}

class _LookedUpWordRow extends ConsumerWidget {
  const _LookedUpWordRow({required this.word, required this.isSaved});

  final LookedUpWord word;
  final bool isSaved;

  /// Saves the word's first entry, from the dictionaries as they are now.
  Future<void> _save(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final vocabulary = ref.read(vocabularyRepositoryProvider);
    String message;
    try {
      final entries = await ref
          .read(dictionaryQueryServiceProvider)
          .searchByExpression(word.expression);
      final entry = entries
          .where((entry) => entry.reading == word.reading)
          .firstOrNull;
      if (entry == null) {
        // Its dictionary was removed or switched off since.
        message = l10n.dictionaryNoResultsFound;
      } else {
        await vocabulary.addWord(
          entry: entry,
          sentenceContext: word.sentenceContext,
          source: word.source,
        );
        logUsage('vocabulary.saved_from_history');
        message = l10n.dictionarySavedWord(expression: word.expression);
      }
    } catch (e) {
      logFailure('vocabulary.history_save_failed', e);
      message = l10n.commonSearchFailed;
    }
    if (!messenger.mounted) return;
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SwipeToDeleteWord(
      key: ValueKey('lookup_${word.id}'),
      expression: word.expression,
      onDelete: () async {
        final history = ref.read(lookupHistoryRepositoryProvider);
        await history.delete(word.id);
        return () => history.restore(word);
      },
      child: ListTile(
        title: Text(word.expression),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              wordPreview(
                expression: word.expression,
                reading: word.reading,
                definition: word.definition,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '${l10n.vocabularyLookedUpTimes(count: word.lookupCount)} · '
              '${vocabularyDate(word.lastLookedUpAt)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        trailing: IconButton(
          icon: Icon(isSaved ? Icons.check : Icons.bookmark_add_outlined),
          tooltip: isSaved
              ? l10n.dictionaryAlreadyInVocabTooltip
              : l10n.dictionarySaveToVocabularyTooltip,
          onPressed: isSaved ? null : () => _save(context, ref),
        ),
        onTap: () => showAppSheet<void>(
          context: context,
          isScrollControlled: true,
          builder: (_) => LookupSheet(
            selectedText: word.expression,
            sentenceContext: word.sentenceContext,
            saveSource: word.source,
            // Opening the list's own row is not another lookup.
            recordInHistory: false,
          ),
        ),
      ),
    );
  }
}
