/// A point of a drawn stroke: where in the drawing area, in logical pixels,
/// and when, in milliseconds.
typedef InkPoint = ({double x, double y, int t});

/// One stroke, from finger down to finger up.
typedef InkStroke = List<InkPoint>;

/// The Japanese model's size, as ML Kit documents its models ("around 20MB").
const handwritingModelSize = '20 MB';

/// Reads one handwritten kanji, with a model that is downloaded once before
/// first use.
abstract interface class HandwritingRecognizer {
  Future<bool> isInstalled();

  /// [wifiOnly]: wait for an unmetered network.
  Future<void> download({required bool wifiOnly});

  Future<void> delete();

  /// Candidates for [strokes], drawn in a [width] by [height] area, best
  /// first: single kanji only, each once.
  Future<List<String>> recognize(
    List<InkStroke> strokes, {
    required double width,
    required double height,
  });
}
