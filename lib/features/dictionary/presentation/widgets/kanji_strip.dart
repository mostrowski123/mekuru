import 'package:material_ui/material_ui.dart';
import 'package:mekuru/l10n/l10n.dart';

/// The top of a kanji input: [title] (what to do, or what was found), then
/// [actions] and Done.
class KanjiInputHeader extends StatelessWidget {
  const KanjiInputHeader({
    super.key,
    required this.title,
    required this.actions,
    required this.onDone,
  });

  final String title;
  final List<Widget> actions;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        spacing: 8,
        children: [
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Wrap(
            spacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ...actions,
              TextButton(
                onPressed: onDone,
                child: Text(context.l10n.commonDone),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Kanji to pick from, in one row that scrolls sideways. Built lazily: one
/// common radical alone matches over a thousand.
class KanjiStrip extends StatelessWidget {
  const KanjiStrip({super.key, required this.kanji, required this.onPicked});

  static const _fontSize = 26.0;
  static const _lineHeight = 1.25;

  final List<String> kanji;
  final ValueChanged<String> onPicked;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.headlineSmall?.copyWith(
      fontSize: _fontSize,
      height: _lineHeight,
      color: scheme.onSecondaryContainer,
    );
    // Sized from the user's text scale so enlarged kanji are never clipped.
    final cell =
        MediaQuery.textScalerOf(context).scale(_fontSize) * _lineHeight + 16;
    return SizedBox(
      height: cell + 16,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: kanji.length,
        itemBuilder: (context, i) => Padding(
          padding: const EdgeInsets.only(right: 4),
          child: GlyphTile(
            glyph: kanji[i],
            style: style,
            minSize: cell,
            background: scheme.secondaryContainer,
            onTap: () => onPicked(kanji[i]),
          ),
        ),
      ),
    );
  }
}

/// One character on a tappable rounded square, at least [minSize] across.
class GlyphTile extends StatelessWidget {
  const GlyphTile({
    super.key,
    required this.glyph,
    required this.style,
    required this.minSize,
    required this.background,
    required this.onTap,
  });

  static final _radius = BorderRadius.circular(8);

  final String glyph;
  final TextStyle? style;
  final double minSize;
  final Color background;

  /// Null: not tappable.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: background,
    borderRadius: _radius,
    child: InkWell(
      borderRadius: _radius,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: minSize, minHeight: minSize),
        // Factors of 1: a bare Center would stretch the tile across a Wrap.
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(glyph, style: style),
        ),
      ),
    ),
  );
}
