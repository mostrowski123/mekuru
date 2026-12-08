import 'package:material_ui/material_ui.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/features/dictionary/presentation/widgets/handwriting_pad.dart';
import 'package:mekuru/features/dictionary/presentation/widgets/radical_picker.dart';

/// The ways to enter a kanji you can't type, as the dictionary search screen
/// and the reader's lookup sheet offer them.
enum KanjiInput {
  radicals,
  handwriting;

  /// One scrollable, so it can drive a draggable sheet's [scrollController].
  Widget build({
    required ValueChanged<String> onPicked,
    required VoidCallback onDone,
    ScrollController? scrollController,
  }) => switch (this) {
    radicals => RadicalPicker(
      onPicked: onPicked,
      onDone: onDone,
      scrollController: scrollController,
    ),
    handwriting => HandwritingPad(
      onPicked: onPicked,
      onDone: onDone,
      scrollController: scrollController,
    ),
  };
}

/// Counts a kanji entered through [input] [from] a screen, never which kanji
/// (CLAUDE.md, Telemetry).
void logKanjiPicked(KanjiInput input, {required String from}) => logUsage(
  'dictionary.kanji_picked',
  attrs: {'from': from, 'via': input.name},
);
