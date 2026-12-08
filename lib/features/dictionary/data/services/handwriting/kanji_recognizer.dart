import 'package:mekuru/core/utils/japanese_text.dart';

/// A point of a drawn stroke: where in the drawing area, in logical pixels,
/// and when, in milliseconds.
typedef InkPoint = ({double x, double y, int t});

/// One stroke, from finger down to finger up.
typedef InkStroke = List<InkPoint>;

/// Reads one handwritten kanji.
abstract interface class KanjiRecognizer {
  /// Candidates for [strokes], drawn in a [width] by [height] area, best
  /// first: single kanji only, each once.
  Future<List<String>> recognize(
    List<InkStroke> strokes, {
    required double width,
    required double height,
  });
}

/// The recognition model, which is downloaded once before first use.
abstract interface class HandwritingModel {
  Future<bool> isInstalled();

  /// [wifiOnly]: wait for an unmetered network.
  Future<void> download({required bool wifiOnly});

  Future<void> delete();
}

/// What the pad offers from a recognizer's answers, which can be kana or
/// several characters: single kanji, each once, in the recognizer's order.
List<String> singleKanji(Iterable<String> candidates) => [
  ...{
    for (final text in candidates)
      if (text.runes.length == 1 && isKanji(text.runes.first)) text,
  },
];
