import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/features/dictionary/data/services/radical_index.dart';
import 'package:mekuru/features/dictionary/presentation/providers/radical_providers.dart';
import 'package:mekuru/features/dictionary/presentation/widgets/kanji_strip.dart';
import 'package:mekuru/l10n/l10n.dart';
import 'package:mekuru/shared/widgets/load_failed_text.dart';

/// Opens a radical picker. Its icon is [radicalButtonGlyph].
class RadicalPickerButton extends StatelessWidget {
  const RadicalPickerButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: context.l10n.dictionarySearchByRadical,
      onPressed: onPressed,
      // A glyph standing in for an icon, sized like one. Screen readers
      // announce the tooltip, not the glyph.
      icon: ExcludeSemantics(
        child: Builder(
          builder: (context) => Text(
            radicalButtonGlyph,
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: IconTheme.of(context).color,
            ),
          ),
        ),
      ),
    );
  }
}

/// Search by radical: tap the parts you can see in a kanji, then tap the
/// kanji among those that contain them all. One scrollable, so it can drive
/// a draggable sheet's [scrollController].
class RadicalPicker extends ConsumerStatefulWidget {
  const RadicalPicker({
    super.key,
    required this.onPicked,
    required this.onDone,
    this.scrollController,
  });

  /// A kanji was tapped. The picker stays open for the next one.
  final ValueChanged<String> onPicked;

  /// The Done button: closes the picker.
  final VoidCallback onDone;

  final ScrollController? scrollController;

  @override
  ConsumerState<RadicalPicker> createState() => _RadicalPickerState();
}

class _RadicalPickerState extends ConsumerState<RadicalPicker> {
  final Set<int> _picked = {};

  void _toggle(int radical) => setState(() {
    if (!_picked.remove(radical)) _picked.add(radical);
  });

  @override
  Widget build(BuildContext context) {
    return ref
        .watch(radicalIndexProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: LoadFailedText(
              error,
              event: 'dictionary.radicals_load_failed',
            ),
          ),
          data: _buildPicker,
        );
  }

  Widget _buildPicker(RadicalIndex index) {
    final selection = index.select(_picked);
    return CustomScrollView(
      controller: widget.scrollController,
      slivers: [
        PinnedHeaderSliver(
          child: ColoredBox(
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            child: _buildHeader(index, selection),
          ),
        ),
        // One chart, as on Jisho: each stroke count is a cell in the flow,
        // followed by its parts, so a screen holds as many as it can.
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
          sliver: SliverToBoxAdapter(
            child: Wrap(
              spacing: _gap,
              runSpacing: _gap,
              children: [
                for (final group in index.strokeGroups) ...[
                  _StrokeCell(strokes: group.strokes),
                  for (final i in group.radicals)
                    _RadicalButton(
                      radical: index.radicals[i],
                      picked: _picked.contains(i),
                      available: selection.available.contains(i),
                      onTap: () => _toggle(i),
                    ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// The picked parts, the kanji that match them, and the picker's actions.
  Widget _buildHeader(RadicalIndex index, RadicalSelection selection) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            children: [
              Text(
                _picked.isEmpty
                    ? l10n.radicalPickerHint
                    : l10n.radicalPickerMatches(
                        count: selection.matches.length,
                      ),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Wrap(
                spacing: 4,
                children: [
                  if (_picked.isNotEmpty)
                    TextButton(
                      onPressed: () => setState(_picked.clear),
                      child: Text(l10n.commonClear),
                    ),
                  TextButton(
                    onPressed: widget.onDone,
                    child: Text(l10n.commonDone),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (_picked.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final i in _picked)
                  InputChip(
                    label: Text(
                      index.radicals[i].display,
                      style: theme.textTheme.titleMedium,
                    ),
                    deleteButtonTooltipMessage: l10n.commonRemove,
                    onDeleted: () => _toggle(i),
                    onPressed: () => _toggle(i),
                  ),
              ],
            ),
          ),
          KanjiStrip(kanji: selection.matches, onPicked: widget.onPicked),
        ],
        const Divider(height: 1),
      ],
    );
  }
}

/// The chart's cells are this big at the default text size, and grow with it.
const _cell = 36.0;
const _gap = 2.0;

/// A stroke count in the chart; the parts after it have that many strokes.
class _StrokeCell extends StatelessWidget {
  const _StrokeCell({required this.strokes});

  final int strokes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: context.l10n.dictionaryKanjiStrokeCount(count: strokes),
      excludeSemantics: true,
      child: GlyphTile(
        glyph: '$strokes',
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.onPrimary,
          fontWeight: FontWeight.w700,
        ),
        minSize: _cell,
        background: theme.colorScheme.primary,
        onTap: null,
      ),
    );
  }
}

class _RadicalButton extends StatelessWidget {
  const _RadicalButton({
    required this.radical,
    required this.picked,
    required this.available,
    required this.onTap,
  });

  final Radical radical;
  final bool picked;
  final bool available;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (background, foreground) = picked
        ? (scheme.primary, scheme.onPrimary)
        : available
        ? (scheme.surfaceContainerHighest, scheme.onSurface)
        : (Colors.transparent, scheme.onSurface.withValues(alpha: 0.3));
    return Semantics(
      button: true,
      selected: picked,
      enabled: available,
      child: GlyphTile(
        glyph: radical.display,
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(color: foreground),
        minSize: _cell,
        background: background,
        onTap: available ? onTap : null,
      ),
    );
  }
}
