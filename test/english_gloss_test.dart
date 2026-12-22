import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/features/dictionary/data/services/english_gloss.dart';

void main() {
  group('englishBaseForms', () {
    test('undoes plurals, verb endings, irregular forms and articles', () {
      for (final (typed, base) in [
        ('dogs', 'dog'),
        ('boxes', 'box'),
        ('parties', 'party'),
        ('eating', 'eat'),
        ('making', 'make'),
        ('running', 'run'),
        ('waited', 'wait'),
        ('hoped', 'hope'),
        ('studied', 'study'),
        ('stopped', 'stop'),
        ('ate', 'eat'),
        ('ran', 'run'),
        ('forgot', 'forget'),
        ('children', 'child'),
        ('the sun', 'sun'),
        ('a car', 'car'),
        ('the dogs', 'dog'),
      ]) {
        expect(englishBaseForms(typed), contains(base), reason: typed);
      }
    });

    test('leaves other words alone', () {
      for (final word in ['eat', 'glass', 'is it', 'sing', 'red', 'bus', '']) {
        expect(englishBaseForms(word), isEmpty, reason: word);
      }
    });
  });

  group('matchGloss', () {
    GlossMatch? match(String term, String text, {int sense = 1}) => matchGloss(
      text,
      sense: sense,
      term: term,
      baseForms: englishBaseForms(term),
    );

    test('the first gloss of the first sense is the headline', () {
      for (final text in [
        'eat',
        'to eat',
        'to eat (a meal)\nto live on',
        'to get eat',
      ]) {
        final result = match('eat', text)!;
        expect(result.isHeadline, isTrue, reason: text);
        expect(result.cost, 0, reason: text);
      }
    });

    test('every form the SQL looks for is a whole gloss', () {
      for (final start in wholeGlossStarts) {
        for (final end in wholeGlossEnds) {
          final text =
              '${start == ') ' ? '(note' : ''}${start}eat$end'
              '${end == ' (' ? 'note)' : ''}';
          expect(match('eat', text.trim())?.isWholeGloss, isTrue, reason: text);
        }
      }
    });

    test('a usage note before the first gloss does not push it back', () {
      // How Jitendex starts 船.
      final ship = match('ship', '〔\n船・舟 only\n〕\nship\nboat')!;
      expect(ship.isHeadline, isTrue);
      expect(match('only', '〔\n船・舟 only\n〕\nship\nboat'), isNull);
    });

    test('a later gloss, a later sense and extra words each cost more', () {
      final headline = match('eat', 'to eat')!;
      final laterGloss = match('eat', 'to have\nto eat')!;
      final laterSense = match('eat', 'to eat', sense: 2)!;
      final longerGloss = match('eat', 'to eat out')!;
      for (final result in [laterGloss, laterSense, longerGloss]) {
        expect(result.cost, greaterThan(headline.cost));
        expect(result.isHeadline, isFalse);
      }
      expect(laterGloss.isWholeGloss, isTrue);
      expect(laterSense.isWholeGloss, isTrue);
      expect(longerGloss.isWholeGloss, isFalse);
    });

    test('a hyphenated word is more than its first part', () {
      for (final gloss in ['dog-ear', 'dog-tired', 'dog/cat']) {
        expect(match('dog', gloss)!.isWholeGloss, isFalse, reason: gloss);
      }
      expect(match('t-shirt', 't-shirt')!.isWholeGloss, isTrue);
      expect(match('hello', 'hello!')!.isWholeGloss, isTrue);
    });

    test('a word still being typed matches, below the finished word', () {
      final half = match('statio', 'station')!;
      expect(half.isWholeGloss, isFalse);
      expect(half.cost, greaterThan(match('station', 'station')!.cost));
    });

    test('an inflected word matches its base, below the word itself', () {
      final result = match('dogs', 'dog')!;
      expect(result.isHeadline, isTrue);
      expect(result.cost, greaterThan(0));
      // Only whole words count for a base form: "doghouse" is not "dogs".
      expect(match('dogs', 'doghouse'), isNull);
    });

    test('text without the word does not match', () {
      expect(match('eat', 'to beat'), isNull);
      expect(match('eat', ''), isNull);
    });
  });
}
