/// Splits a Japanese reading into morae (rhythmic units).
///
/// Small kana (ゃゅょぁぃぅぇぉ and katakana equivalents) combine with the
/// preceding character into a single mora. ー, っ, ッ, and ん/ン are
/// individual morae.
List<String> splitIntoMorae(String reading) {
  const smallKana = {
    'ゃ',
    'ゅ',
    'ょ',
    'ぁ',
    'ぃ',
    'ぅ',
    'ぇ',
    'ぉ',
    'ャ',
    'ュ',
    'ョ',
    'ァ',
    'ィ',
    'ゥ',
    'ェ',
    'ォ',
  };

  final morae = <String>[];
  final runes = reading.runes.toList();

  for (var i = 0; i < runes.length; i++) {
    final char = String.fromCharCode(runes[i]);
    // Check if next character is a small kana that should combine
    if (i + 1 < runes.length) {
      final next = String.fromCharCode(runes[i + 1]);
      if (smallKana.contains(next)) {
        morae.add('$char$next');
        i++; // skip the small kana
        continue;
      }
    }
    morae.add(char);
  }

  return morae;
}

/// Where a pitch diagram draws at [fontSize]: shared by the app's diagram
/// and the graph on Anki cards, so the two look alike.
class PitchDiagramGeometry {
  const PitchDiagramGeometry(this.fontSize);

  final double fontSize;

  static const dotRadius = 3.0;
  static const particleDotRadius = dotRadius * 0.7;
  static const lineWidth = 1.5;
  static const moraSpacing = 4.0;
  static const particleExtraSpacing = 6.0;

  /// Height of the dots' area, above the kana.
  double get pitchAreaHeight => fontSize * 1.1;
  double get highY => dotRadius + 2;
  double get lowY => pitchAreaHeight - dotRadius - 2;

  /// Top of the kana.
  double get textTop => pitchAreaHeight + 2;
  double get height => pitchAreaHeight + fontSize + 4;

  /// Centre of the particle's dot after a mora ending at [lastMoraRight].
  double particleX(double lastMoraRight) =>
      lastMoraRight + particleExtraSpacing + dotRadius * 2;
}

/// Generates a list of high/low pitch values for each mora.
///
/// Returns a list of booleans where `true` = high pitch, or null when
/// [position] cannot be a downstep of a word with [moraCount] morae (bad
/// dictionary data).
/// The list length is `moraCount + 1` (extra for the particle).
///
/// Pitch patterns:
/// - position 0 (heiban): L H H H ... H (particle stays high)
/// - position 1 (atamadaka): H L L L ... L (drops after first)
/// - 1 < position < n (nakadaka): L H ... H L ... L (drops after position)
/// - position == n (odaka): L H H ... H L (drops on particle)
List<bool>? pitchPattern(int position, int moraCount) {
  final n = moraCount;
  if (position < 0 || position > n + 1) return null;
  // length = morae + 1 for particle
  final pattern = List<bool>.filled(n + 1, false);

  if (position == 0) {
    // Heiban: LHHH...H (particle high)
    for (var i = 1; i <= n; i++) {
      pattern[i] = true;
    }
  } else if (position == 1) {
    // Atamadaka: HLLL...L
    pattern[0] = true;
  } else {
    // Nakadaka or Odaka: LHHHLL...L
    for (var i = 1; i < position; i++) {
      pattern[i] = true;
    }
    // For odaka (position == n), the last mora is high
    if (position <= n) {
      pattern[position - 1] = true;
    }
  }

  return pattern;
}
