// ignore_for_file: discarded_futures, unawaited_futures
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mekuru/core/database/database_provider.dart'
    show DictionaryMeta;
import 'package:mekuru/core/platform/file_pick.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/core/utils/storage_full.dart';
import 'package:mekuru/features/backup/data/models/pending_dictionary_restore.dart';
import 'package:mekuru/features/backup/presentation/providers/backup_providers.dart';
import 'package:mekuru/features/dictionary/data/models/dictionary_catalog.dart';
import 'package:mekuru/features/dictionary/data/models/dictionary_meta.dart'
    show userDictionaryId;
import 'package:mekuru/features/dictionary/data/services/dictionary_importer.dart'
    show DictionaryParseException;
import 'package:mekuru/features/dictionary/data/services/lookup_benchmark.dart';
import 'package:mekuru/features/dictionary/presentation/providers/dictionary_providers.dart';
import 'package:mekuru/features/dictionary/presentation/screens/dictionary_catalog_screen.dart';
import 'package:mekuru/features/dictionary/presentation/widgets/delete_dictionary_dialog.dart';
import 'package:mekuru/features/settings/presentation/providers/fixed_dictionary_providers.dart';
import 'package:mekuru/features/settings/presentation/screens/downloads_screen.dart';
import 'package:mekuru/l10n/generated/app_localizations.dart';
import 'package:mekuru/l10n/l10n.dart';
import 'package:mekuru/shared/theme/app_theme.dart';
import 'package:mekuru/shared/utils/app_routes.dart';
import 'package:mekuru/shared/utils/haptics.dart';
import 'package:mekuru/shared/utils/pending_drag_order.dart';
import 'package:mekuru/shared/widgets/load_failed_text.dart';
import 'package:mekuru/shared/widgets/scroll_end_inset.dart';
import 'package:url_launcher/url_launcher.dart';

/// Screen for managing imported Yomitan dictionaries.
class DictionaryManagerScreen extends ConsumerStatefulWidget {
  const DictionaryManagerScreen({super.key});

  @override
  ConsumerState<DictionaryManagerScreen> createState() =>
      _DictionaryManagerScreenState();
}

class _DictionaryManagerScreenState
    extends ConsumerState<DictionaryManagerScreen> {
  /// Optimistic order while a reorder's stream echo is in flight.
  /// See [pendingDragOrder].
  List<dynamic>? _localOrder;
  bool _isApplyingPendingRestore = false;

  /// Dictionary IDs with a delete operation in flight. Used to swap the
  /// trash icon for a progress indicator and disable row controls.
  final Set<int> _deleting = <int>{};

  /// Deleted dictionaries the list stream still shows. Drift refetches it
  /// only after every delete queued behind this one, so without hiding them
  /// each finished row would reappear until the last delete is done.
  final Set<int> _deleted = <int>{};

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dictionariesAsync = ref.watch(dictionariesProvider);
    final importState = ref.watch(dictionaryImportProvider);
    final pendingRestoreAsync = ref.watch(
      pendingDictionaryRestorePreviewProvider,
    );
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.dictionaryManagerTitle),
        actions: [
          if (kDebugMode)
            IconButton(
              icon: const Icon(Icons.speed),
              tooltip: 'A/B benchmark lookup (debug)',
              onPressed: () => _runLookupBenchmark(context, ref),
            ),
          IconButton(
            icon: const Icon(Icons.library_add_outlined),
            tooltip: l10n.dictionaryManagerMoreDictionariesTooltip,
            onPressed: () => Navigator.of(context).push(
              namedRoute(
                'dictionary_catalog',
                (_) => const DictionaryCatalogScreen(),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: l10n.commonHelp,
            onPressed: () => _showHelpDialog(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: importState.isImporting
            ? null
            : () => _importDictionary(context, ref),
        tooltip: l10n.dictionaryManagerImportTooltip,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          if (importState.isImporting) _buildProgressBanner(importState),
          if (importState.failure case final failure?)
            _buildErrorBanner(context, _importFailure(l10n, failure)),
          if (importState.imported case final imported?)
            _buildSuccessBanner(context, _imported(l10n, imported)),
          _buildPendingRestoreCard(pendingRestoreAsync),
          Expanded(
            child: dictionariesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: LoadFailedText(
                  err,
                  event: 'dictionary.manager_load_failed',
                ),
              ),
              data: (streamed) {
                _deleted.retainWhere((id) => streamed.any((d) => d.id == id));
                final dictionaries = [
                  for (final d in streamed)
                    if (!_deleted.contains(d.id)) d,
                ];
                if (dictionaries.isEmpty) {
                  _localOrder = null;
                  return _buildEmptyState();
                }
                // Same content once retired, so no setState needed here.
                _localOrder = pendingDragOrder(
                  _localOrder,
                  dictionaries,
                  (d) => d.id as int,
                );
                final displayList = _localOrder ?? dictionaries;
                return ReorderableListView.builder(
                  padding: EdgeInsets.only(
                    top: 8,
                    bottom: 8 + scrollEndInset(context),
                  ),
                  itemCount: displayList.length,
                  onReorderItem: (oldIndex, newIndex) {
                    final reordered = List.of(displayList);
                    final item = reordered.removeAt(oldIndex);
                    reordered.insert(newIndex, item);
                    setState(() => _localOrder = reordered);
                    // _localOrder retires in build once the stream echoes
                    // this order.
                    ref
                        .read(dictionaryRepositoryProvider)
                        .reorderDictionaries(
                          reordered.map((d) => d.id as int).toList(),
                        );
                  },
                  itemBuilder: (context, index) => _buildDictionaryTile(
                    context,
                    ref,
                    displayList[index],
                    index: index,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBanner(DictionaryImportState state) {
    final l10n = context.l10n;
    // Otherwise the label is the running entry count, too chatty to announce.
    final namesDictionary = state.dictionariesTotal > 0 || state.step != null;
    final label = state.dictionariesTotal > 0
        ? l10n.dictionaryImportImportingCollection(
            name: state.currentDictionary ?? '',
            current: state.dictionariesProcessed + 1,
            total: state.dictionariesTotal,
          )
        : switch (state.step) {
            DictionaryImportStep.parsingCollection =>
              l10n.dictionaryImportParsingCollection,
            DictionaryImportStep.finishing => l10n.dictionaryImportFinishing,
            null => l10n.dictionaryImportImportingEntries(
              processed: state.processedEntries,
              total: state.totalEntries,
            ),
          };

    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.blue.withValues(alpha: 0.1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Semantics(
                  container: true,
                  liveRegion: namesDictionary,
                  child: Text(
                    label,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: state.progress),
          if (state.totalEntries > 0)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l10n.dictionaryImportEntriesProgress(
                  processed: state.processedEntries,
                  total: state.totalEntries,
                ),
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner(BuildContext context, String text) {
    return Container(
      padding: const EdgeInsets.all(12),
      color: Theme.of(context).colorScheme.errorContainer,
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: Theme.of(context).colorScheme.onErrorContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              container: true,
              liveRegion: true,
              child: Text(
                text,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessBanner(BuildContext context, String text) {
    return Container(
      padding: const EdgeInsets.all(12),
      color: Colors.green.withValues(alpha: 0.1),
      child: Row(
        children: [
          Icon(
            Icons.check_circle_outline,
            color: Theme.of(context).colorScheme.success,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              container: true,
              liveRegion: true,
              child: Text(text),
            ),
          ),
        ],
      ),
    );
  }

  /// What the last import added.
  static String _imported(
    AppLocalizations l10n,
    DictionaryImportResult imported,
  ) => switch (imported) {
    (:final entries, dictionaries: null) => l10n.dictionaryImportedEntries(
      count: entries,
    ),
    (entries: _, dictionaries: 0) => l10n.dictionaryImportNoneInCollection,
    (:final entries, :final dictionaries?) => l10n.dictionaryImportedCollection(
      dictionaries: dictionaries,
      entries: entries,
    ),
  };

  /// Why the last import failed; never the error's own text.
  static String _importFailure(AppLocalizations l10n, Object failure) =>
      switch (failure) {
        _ when isStorageFull(failure) => l10n.localOcrStorageFull,
        // A file that isn't a zip, or a zip or JSON that doesn't parse.
        FormatException() ||
        DictionaryParseException() => l10n.dictionaryImportUnreadable,
        _ => l10n.dictionaryImportFailed,
      };

  Widget _buildPendingRestoreCard(
    AsyncValue<PendingDictionaryRestorePreview?> pendingRestoreAsync,
  ) {
    return pendingRestoreAsync.when(
      data: (preview) {
        if (preview == null) return const SizedBox.shrink();

        final l10n = context.l10n;
        final theme = Theme.of(context);
        final canApply = preview.canApply && !_isApplyingPendingRestore;

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Card(
            color: theme.colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.settings_backup_restore,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.dictionaryManagerPendingBackupTitle,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.dictionaryManagerPendingBackupBody,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.dictionaryManagerPendingBackupMatching(
                      count: preview.matchingCount,
                    ),
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.dictionaryManagerPendingBackupMissing(
                      count: preview.missingCount,
                    ),
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  if (preview.canApply)
                    FilledButton.icon(
                      onPressed: canApply ? _confirmApplyPendingRestore : null,
                      icon: _isApplyingPendingRestore
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.done_all),
                      label: Text(
                        l10n.dictionaryManagerPendingBackupApplyButton,
                      ),
                    )
                  else
                    Text(
                      l10n.dictionaryManagerPendingBackupNoMatches,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
    );
  }

  Widget _buildEmptyState() {
    final l10n = context.l10n;
    final hintColor = Theme.of(context).colorScheme.onSurfaceVariant;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.book_outlined, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            l10n.dictionaryNoDictionariesTitle,
            style: TextStyle(fontSize: 18, color: hintColor),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.dictionaryManagerEmptySubtitle,
            style: TextStyle(color: hintColor),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            icon: const Icon(Icons.download),
            label: Text(l10n.dictionaryManagerBrowseDownloads),
            onPressed: () {
              AppHaptics.light();
              Navigator.of(
                context,
              ).push(namedRoute('downloads', (_) => const DownloadsScreen()));
            },
          ),
          const SizedBox(height: 4),
          Text(
            l10n.dictionaryManagerBrowseDownloadsCaption,
            style: TextStyle(color: hintColor, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmApplyPendingRestore() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.dictionaryManagerPendingBackupWarningTitle),
        content: Text(l10n.dictionaryManagerPendingBackupWarningBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.dictionaryManagerPendingBackupApplyButton),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _applyPendingRestore();
    }
  }

  Future<void> _applyPendingRestore() async {
    if (!mounted || _isApplyingPendingRestore) return;
    // Resolved while still mounted: the screen can unmount during the awaits.
    final container = ProviderScope.containerOf(context, listen: false);

    setState(() {
      _isApplyingPendingRestore = true;
      _localOrder = null;
    });

    try {
      final result = await container
          .read(pendingDictionaryRestoreServiceProvider)
          .applyPendingRestore(container.read(dictionaryRepositoryProvider));

      container.invalidate(pendingDictionaryRestorePreviewProvider);

      if (!mounted) return;

      if (result.appliedCount == 0) {
        _showMessage(
          context.l10n.dictionaryManagerPendingBackupNoMatches,
          isError: true,
        );
      } else {
        _showMessage(
          context.l10n.dictionaryManagerPendingBackupApplied(
            applied: result.appliedCount,
            missing: result.missingCount,
          ),
        );
      }
    } catch (e) {
      logFailure('dictionary.pending_restore_failed', e);
      if (!mounted) return;
      _showMessage(
        context.l10n.dictionaryManagerPendingBackupFailed,
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isApplyingPendingRestore = false);
      }
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  Widget _buildDictionaryTile(
    BuildContext context,
    WidgetRef ref,
    DictionaryMeta dict, {
    required int index,
  }) {
    final l10n = context.l10n;
    final isUserDictionary = dict.id == userDictionaryId;
    final name = isUserDictionary
        ? l10n.userDictionaryName
        : dictionaryDisplayName(dict.name);
    final date = _formatDate(dict.dateImported);
    final version = dictionaryVersion(dict);
    final isDeleting = _deleting.contains(dict.id);

    return Card(
      key: ValueKey(dict.id),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: ReorderableDragStartListener(
          index: index,
          child: const Icon(Icons.drag_handle),
        ),
        title: Text(name),
        subtitle: isUserDictionary
            ? Text(
                l10n.userDictionarySubtitle,
                style: Theme.of(context).textTheme.bodySmall,
              )
            : Consumer(
                builder: (context, ref, _) => Text(
                  [
                    // A row with no words to look up says what it holds.
                    if (ref
                            .watch(frequencyOnlyDictionaryProvider(dict.id))
                            .value ??
                        false)
                      l10n.downloadsStarterPackWordFrequency,
                    version == null
                        ? l10n.dictionaryManagerImportedOn(date: date)
                        : l10n.dictionaryManagerImportedOnVersion(
                            date: date,
                            version: version,
                          ),
                  ].join('\n'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Switch(
              value: dict.isEnabled,
              onChanged: isDeleting
                  ? null
                  : (value) {
                      ref
                          .read(dictionaryRepositoryProvider)
                          .toggleDictionary(dict.id, isEnabled: value);
                      logUsage('dictionary.toggled', attrs: {'enabled': value});
                    },
            ),
            if (isDeleting)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: context.l10n.commonDelete,
                onPressed: () => _confirmDelete(
                  context,
                  dict.id,
                  name,
                  body: isUserDictionary ? l10n.userDictionaryDeleteBody : null,
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  void _showHelpDialog(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.dictionaryManagerTitle),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.dictionaryManagerSupportedFormatsTitle,
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Text(l10n.dictionaryManagerSupportedFormatsYomitan),
              const SizedBox(height: 12),
              Text(l10n.dictionaryManagerSupportedFormatsCollection),
              const SizedBox(height: 16),
              Text(
                l10n.dictionaryManagerOrderTitle,
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Text(l10n.dictionaryManagerOrderBody),
              const SizedBox(height: 16),
              Text(
                l10n.dictionaryManagerEnablingTitle,
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Text(l10n.dictionaryManagerEnablingBody),
              const SizedBox(height: 16),
              Text(
                l10n.dictionaryManagerFindingTitle,
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: l10n.dictionaryManagerFindingPrefix),
                    TextSpan(
                      text: 'yomitan.wiki/dictionaries',
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        decoration: TextDecoration.underline,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () => launchUrl(
                          Uri.parse('https://yomitan.wiki/dictionaries/'),
                          mode: LaunchMode.externalApplication,
                        ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.commonOk),
          ),
        ],
      ),
    );
  }

  Future<void> _importDictionary(BuildContext context, WidgetRef ref) async {
    // Read before the picker opens: on Android it answers only once it has
    // copied the file (seconds for a large zip), and the user may have left
    // this screen by then. The import itself outlives the screen.
    final importer = ref.read(dictionaryImportProvider.notifier);
    switch (await pickFiles(extensions: const ['zip', 'json'])) {
      case FileDialogDone(:final value):
        importer.importDictionary(value.first);
      case FileDialogFailed(:final failure):
        if (context.mounted) _showMessage(failure.message(context.l10n));
      case FileDialogCancelled():
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    int id,
    String name, {
    String? body,
  }) async {
    // Resolved before the dialog opens: the screen can unmount while it's up.
    final container = ProviderScope.containerOf(context, listen: false);

    if (await confirmDeleteDictionary(context, name, body: body)) {
      if (mounted) setState(() => _deleting.add(id));
      try {
        await container.read(dictionaryRepositoryProvider).deleteDictionary(id);
        _deleted.add(id);
        // Refresh download status so the downloads page reflects the deletion.
        for (final dictionary in FixedDictionary.values) {
          container
              .read(fixedDictionaryProvider(dictionary).notifier)
              .checkStatus();
        }
      } finally {
        if (mounted) setState(() => _deleting.remove(id));
      }
    }
  }

  Future<void> _runLookupBenchmark(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Running lookup benchmark...'),
        duration: Duration(seconds: 2),
      ),
    );

    try {
      final service = ref.read(dictionaryQueryServiceProvider);
      final report = await LookupBenchmark(service).run();
      final fuzzyReport = await FuzzySearchBenchmark(service).run();
      if (!mounted) return;
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'p50 ${(report.legacyP50 / 1000).toStringAsFixed(1)}ms → '
            '${(report.batchedP50 / 1000).toStringAsFixed(1)}ms '
            '(${report.speedupP50.toStringAsFixed(1)}× faster). '
            'Fuzzy p50 ${(fuzzyReport.p50 / 1000).toStringAsFixed(1)}ms. '
            'See console for details.',
          ),
          duration: const Duration(seconds: 8),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text('Benchmark failed: $e')));
    }
  }
}
