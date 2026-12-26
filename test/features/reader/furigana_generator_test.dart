import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/features/reader/data/models/reader_settings.dart';
import 'package:mekuru/features/reader/data/services/furigana_generator.dart';
import 'package:mekuru/features/reader/data/services/mecab_service.dart';

import '../../shared/fake_furigana_tokenizer.dart';

Future<Map<String, Object?>> _generateOne(
  Map<String, List<TokenInfo>> tokensByInput,
  String input,
) async {
  final generator = FuriganaGenerator(FakeFuriganaTokenizer(tokensByInput));
  return (await generator.generate([input]))!.first;
}

void main() {
  group('FuriganaGenerator', () {
    test('returns null when the tokenizer is unavailable', () async {
      // An uninitialized MeCab must surface as "unavailable" (null), never as
      // plain unannotated segments — the JS bridge caches those permanently.
      final generator = FuriganaGenerator(
        FakeFuriganaTokenizer(const {}, ready: false),
      );
      expect(await generator.generate(['食べた']), isNull);
    });

    test('emits a single bare segment when input has no tokens', () async {
      final result = await _generateOne({}, 'hello');
      expect(result, {
        'source': 'hello',
        'segments': [
          {'t': 'hello'},
        ],
      });
    });

    test('aligns kanji+kana within a single token', () async {
      // 食べた → token surface "食べた", reading "タベタ"
      final result = await _generateOne({
        '食べた': [fakeToken('食べた', 'タベタ', 0)],
      }, '食べた');
      expect(result['source'], '食べた');
      expect(result['segments'], [
        {'t': '食', 'f': 'た'},
        {'t': 'べた'},
      ]);
    });

    test('keeps the kanji the book prints when the token has another form '
        'of it', () async {
      // The book has 噓 (U+5653); MeCab was given 嘘 (U+5618).
      final result = await _generateOne({
        '噓だ': [fakeToken('嘘', 'ウソ', 0), fakeToken('だ', '', 1)],
      }, '噓だ');
      expect(result['segments'], [
        {'t': '噓', 'f': 'うそ'},
        {'t': 'だ'},
      ]);
    });

    test('multiple tokens with mixed kanji/kana', () async {
      // 今日は晴れだ
      // tokens (fake): 今日(キョウ)@0, は()@2, 晴れ(ハレ)@3, だ()@5
      final result = await _generateOne({
        '今日は晴れだ': [
          fakeToken('今日', 'キョウ', 0),
          fakeToken('は', '', 2),
          fakeToken('晴れ', 'ハレ', 3),
          fakeToken('だ', '', 5),
        ],
      }, '今日は晴れだ');
      expect(result['segments'], [
        {'t': '今日', 'f': 'きょう'},
        {'t': 'は'},
        {'t': '晴', 'f': 'は'},
        {'t': 'れ'},
        {'t': 'だ'},
      ]);
    });

    test('token without a reading is emitted as bare text', () async {
      final result = await _generateOne({
        'abc': [fakeToken('abc', '', 0)],
      }, 'abc');
      expect(result['segments'], [
        {'t': 'abc'},
      ]);
    });

    test('gaps between tokens are filled with bare text', () async {
      final result = await _generateOne({
        'a食b': [fakeToken('食', 'ショク', 1)],
      }, 'a食b');
      expect(result['segments'], [
        {'t': 'a'},
        {'t': '食', 'f': 'しょく'},
        {'t': 'b'},
      ]);
    });

    test('generate processes batched inputs in order', () async {
      final generator = FuriganaGenerator(
        FakeFuriganaTokenizer({
          '行く': [fakeToken('行く', 'イク', 0)],
          'なし': const <TokenInfo>[],
        }),
      );
      final result = (await generator.generate(['行く', 'なし']))!;
      expect(result.length, 2);
      expect(result[0]['source'], '行く');
      expect((result[0]['segments'] as List).first, {'t': '行', 'f': 'い'});
      expect(result[1]['source'], 'なし');
      expect((result[1]['segments'] as List).first, {'t': 'なし'});
    });

    test('skipToken emits skipped tokens as bare text', () async {
      final generator = FuriganaGenerator(
        FakeFuriganaTokenizer({
          '憂鬱な日': [
            fakeToken('憂鬱', 'ユウウツ', 0),
            fakeToken('な', '', 2),
            fakeToken('日', 'ヒ', 3),
          ],
        }),
        skipToken: (t) => t.surface == '日',
      );
      final result = (await generator.generate(['憂鬱な日']))!.first;
      expect(result['segments'], [
        {'t': '憂鬱', 'f': 'ゆううつ'},
        {'t': 'な'},
        {'t': '日'},
      ]);
    });

    test('empty input produces empty segments', () async {
      final result = await _generateOne({}, '');
      expect(result, {
        'source': '',
        'segments': const <Map<String, Object?>>[],
      });
    });
  });

  group('furiganaGeneratorFor / authoredRubyStripFor', () {
    final known = '日本'.runes.toSet();

    test('unfiltered modes install no word filter', () {
      for (final mode in [
        FuriganaMode.hide,
        FuriganaMode.book,
        FuriganaMode.all,
      ]) {
        expect(furiganaWordFilter(mode, 3), isNull, reason: '$mode');
        expect(
          furiganaGeneratorFor(mode, 3).skipToken,
          isNull,
          reason: '$mode',
        );
        expect(authoredRubyStripFor(mode, 3), isNull, reason: '$mode');
      }
    });

    test('the word filter says whether a word still needs furigana', () {
      final needs = furiganaWordFilter(
        FuriganaMode.wanikani,
        3,
        knownKanji: known,
      )!;
      expect(needs('日本'), isFalse);
      expect(needs('日本語'), isTrue);
      expect(needs('かな'), isFalse);
    });

    test('aboveLevel filters by JLPT level and ignores the known set', () {
      final skip = furiganaGeneratorFor(
        FuriganaMode.aboveLevel,
        3,
        knownKanji: '憂'.runes.toSet(),
      ).skipToken!;
      expect(skip(fakeToken('一', 'イチ', 0)), isTrue);
      expect(skip(fakeToken('憂鬱', 'ユウウツ', 0)), isFalse);
      expect(authoredRubyStripFor(FuriganaMode.aboveLevel, 3)!('一'), isTrue);
      expect(authoredRubyStripFor(FuriganaMode.aboveLevel, 3)!('憂鬱'), isFalse);
    });

    test('wanikani skips tokens whose kanji are all known', () {
      final skip = furiganaGeneratorFor(
        FuriganaMode.wanikani,
        3,
        knownKanji: known,
      ).skipToken!;
      expect(skip(fakeToken('日本', 'ニホン', 0)), isTrue);
      expect(skip(fakeToken('日本語', 'ニホンゴ', 0)), isFalse);
      expect(skip(fakeToken('かな', 'カナ', 0)), isTrue);
    });

    test('wanikani strips authored ruby whose base is fully known', () {
      final strip = authoredRubyStripFor(
        FuriganaMode.wanikani,
        3,
        knownKanji: known,
      )!;
      expect(strip('日本'), isTrue);
      expect(strip('日本語'), isFalse);
    });

    test('wanikani with an empty known set annotates every kanji', () {
      final skip = furiganaGeneratorFor(FuriganaMode.wanikani, 3).skipToken!;
      expect(skip(fakeToken('日', 'ヒ', 0)), isFalse);
      expect(skip(fakeToken('かな', 'カナ', 0)), isTrue);
    });

    test('wanikani generator emits known-only tokens bare', () async {
      final generator = FuriganaGenerator(
        FakeFuriganaTokenizer({
          '日本の言葉': [
            fakeToken('日本', 'ニホン', 0),
            fakeToken('の', '', 2),
            fakeToken('言葉', 'コトバ', 3),
          ],
        }),
        skipToken: furiganaGeneratorFor(
          FuriganaMode.wanikani,
          3,
          knownKanji: known,
        ).skipToken,
      );
      final result = (await generator.generate(['日本の言葉']))!.first;
      expect(result['segments'], [
        {'t': '日本'},
        {'t': 'の'},
        {'t': '言葉', 'f': 'ことば'},
      ]);
    });
  });
}
