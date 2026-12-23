// The pieces the Vocabulary tab's two lists share.
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/l10n/l10n.dart';

/// A word's one-line preview: its reading, when that says something the word
/// does not, and [definition].
String wordPreview({
  required String expression,
  required String reading,
  required String definition,
}) => reading.isNotEmpty && reading != expression
    ? '$reading - $definition'
    : definition;

String vocabularyDate(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

/// A list of words under its search field. [onSearch] gets what is typed in
/// [controller]'s field; [words] are those that match it.
class SearchableWordList<T> extends StatelessWidget {
  const SearchableWordList({
    super.key,
    required this.controller,
    required this.hint,
    required this.onSearch,
    required this.words,
    required this.rowBuilder,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onSearch;
  final List<T> words;
  final Widget Function(T word) rowBuilder;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    void clear() {
      controller.clear();
      onSearch('');
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: controller,
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: controller.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      tooltip: l10n.commonClearSearch,
                      onPressed: clear,
                    ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              filled: true,
            ),
            onChanged: onSearch,
          ),
        ),
        Expanded(
          child: words.isEmpty
              ? VocabularyMessage(
                  icon: Icons.search_off_outlined,
                  title: l10n.vocabularyNoMatches(query: controller.text),
                  subtitle: l10n.vocabularyNoMatchesSubtitle,
                  actions: [
                    OutlinedButton(
                      onPressed: clear,
                      child: Text(l10n.commonClearSearch),
                    ),
                  ],
                )
              : ListView.separated(
                  itemCount: words.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (_, index) => rowBuilder(words[index]),
                ),
        ),
      ],
    );
  }
}

/// What a list says in place of its words: that there are none yet, or none
/// that match.
class VocabularyMessage extends StatelessWidget {
  const VocabularyMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actions = const [],
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 64,
              color: theme.colorScheme.onSurfaceVariant.withAlpha(100),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 12,
                children: actions,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A row whose word a swipe deletes, with Undo.
class SwipeToDeleteWord extends StatelessWidget {
  const SwipeToDeleteWord({
    required Key super.key,
    required this.expression,
    required this.onDelete,
    required this.child,
  });

  final String expression;

  /// Deletes the word and returns what Undo does.
  final Future<VoidCallback> Function() onDelete;
  final Widget child;

  @override
  Widget build(BuildContext context) => Dismissible(
    key: key!,
    direction: DismissDirection.endToStart,
    background: Container(
      color: Colors.red,
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 16),
      child: const Icon(Icons.delete, color: Colors.white),
    ),
    onDismissed: (_) async {
      // Taken now: the row is gone once its word is deleted.
      final messenger = ScaffoldMessenger.of(context);
      final l10n = context.l10n;
      final undo = await onDelete();
      if (!messenger.mounted) return;
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.vocabularyDeletedWord(expression: expression)),
            action: SnackBarAction(label: l10n.commonUndo, onPressed: undo),
          ),
        );
    },
    child: child,
  );
}
