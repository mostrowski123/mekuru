import 'package:material_ui/material_ui.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/features/dictionary/data/services/radical_index.dart'
    show radicalButtonGlyph;
import 'package:mekuru/features/dictionary/presentation/widgets/handwriting_pad.dart';
import 'package:mekuru/features/dictionary/presentation/widgets/radical_picker.dart';
import 'package:mekuru/l10n/l10n.dart';

/// The ways to enter a kanji you can't type, as the dictionary search screen
/// and the reader's lookup sheet offer them.
enum KanjiInput {
  radicals,
  handwriting;

  /// One scrollable, so it can drive a draggable sheet's [scrollController].
  /// Each kanji picked is counted as entered [from] that screen, never which
  /// kanji (CLAUDE.md, Telemetry), and goes to [onPicked].
  Widget build({
    required String from,
    required ValueChanged<String> onPicked,
    required VoidCallback onDone,
    ScrollController? scrollController,
  }) {
    void picked(String kanji) {
      logUsage('dictionary.kanji_picked', attrs: {'from': from, 'via': name});
      onPicked(kanji);
    }

    return switch (this) {
      radicals => RadicalPicker(
        onPicked: picked,
        onDone: onDone,
        scrollController: scrollController,
      ),
      handwriting => HandwritingPad(
        onPicked: picked,
        onDone: onDone,
        scrollController: scrollController,
      ),
    };
  }
}

/// A button for each [KanjiInput], for the end of a text field.
class KanjiInputButtons extends StatelessWidget {
  const KanjiInputButtons({super.key, required this.onOpen});

  final ValueChanged<KanjiInput> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: l10n.dictionarySearchByRadical,
          onPressed: () => onOpen(KanjiInput.radicals),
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
        ),
        IconButton(
          tooltip: l10n.dictionarySearchByHandwriting,
          onPressed: () => onOpen(KanjiInput.handwriting),
          icon: const Icon(Icons.draw_outlined),
        ),
      ],
    );
  }
}
