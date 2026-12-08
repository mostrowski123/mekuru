import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/features/dictionary/data/services/pitch_pattern.dart';

void main() {
  group('splitIntoMorae', () {
    test('joins a combining small kana to the kana before it', () {
      expect(splitIntoMorae('きょう'), ['きょ', 'う']);
      expect(splitIntoMorae('シャツ'), ['シャ', 'ツ']);
    });

    test('keeps a small tsu as a mora of its own', () {
      expect(splitIntoMorae('がっこう'), ['が', 'っ', 'こ', 'う']);
    });
  });

  group('pitchPattern', () {
    // One entry per mora plus the particle; true is high.
    test('heiban rises and stays high through the particle', () {
      expect(pitchPattern(0, 3), [false, true, true, true]);
    });

    test('atamadaka is high only on the first mora', () {
      expect(pitchPattern(1, 3), [true, false, false, false]);
    });

    test('nakadaka drops after the downstep mora', () {
      expect(pitchPattern(2, 3), [false, true, false, false]);
    });

    test('odaka drops on the particle', () {
      expect(pitchPattern(3, 3), [false, true, true, false]);
    });

    test('a downstep past the particle is not a pattern', () {
      expect(pitchPattern(5, 3), isNull);
    });

    test('a negative downstep is not a pattern', () {
      expect(pitchPattern(-1, 3), isNull);
    });
  });
}
