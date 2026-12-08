import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/features/reader/data/services/mecab_service.dart';
import 'package:mekuru/features/reader/data/services/ruby_small_kana.dart';

import '../../shared/fake_furigana_tokenizer.dart';

/// 合宿に行く, as MeCab reads it.
final _gasshuku = [
  fakeToken('合宿', 'ガッシュク', 0),
  fakeToken('に', 'ニ', 2),
  fakeToken('行く', 'イク', 3),
];

List<String?> _fix(List<TokenInfo> tokens, String text, List<RubyRun> runs) =>
    smallKanaRubyFix(FakeFuriganaTokenizer({text: tokens}), text, runs);

void main() {
  test('ruby over the whole word gets its small kana back', () {
    expect(_fix(_gasshuku, '合宿に行く', [(start: 0, end: 2, rt: 'がつしゆく')]), [
      'がっしゅく',
    ]);
  });

  test('ruby kanji by kanji is read as one word and split back', () {
    expect(
      _fix(_gasshuku, '合宿に行く', [
        (start: 0, end: 1, rt: 'がつ'),
        (start: 1, end: 2, rt: 'しゆく'),
      ]),
      ['がっ', 'しゅく'],
    );
  });

  test('katakana furigana stays katakana', () {
    expect(_fix(_gasshuku, '合宿に行く', [(start: 0, end: 2, rt: 'ガツシユク')]), [
      'ガッシュク',
    ]);
  });

  test('furigana already in small kana is left alone', () {
    expect(_fix(_gasshuku, '合宿に行く', [(start: 0, end: 2, rt: 'がっしゅく')]), [null]);
  });

  test('a full-size kana the word really has stays full size', () {
    expect(
      _fix([fakeToken('規約', 'キヤク', 0)], '規約', [(start: 0, end: 2, rt: 'きやく')]),
      [null],
    );
  });

  test('furigana that does not match the reading is left alone', () {
    expect(_fix(_gasshuku, '合宿に行く', [(start: 0, end: 2, rt: 'あいうえお')]), [null]);
  });

  test('ruby over part of a word is left alone', () {
    expect(_fix(_gasshuku, '合宿に行く', [(start: 1, end: 2, rt: 'しゆく')]), [null]);
  });

  test('ruby over a kanji before its okurigana is read on its own', () {
    expect(
      _fix(
        [fakeToken('待っ', 'マッ', 0), fakeToken('て', 'テ', 2)],
        '待って',
        [(start: 0, end: 1, rt: 'ま')],
      ),
      [null],
    );
  });

  test('separate words are fixed separately', () {
    expect(
      _fix(
        [
          fakeToken('合宿', 'ガッシュク', 0),
          fakeToken('と', 'ト', 2),
          fakeToken('学校', 'ガッコウ', 3),
        ],
        '合宿と学校',
        [(start: 0, end: 2, rt: 'がつしゆく'), (start: 3, end: 5, rt: 'がつこう')],
      ),
      ['がっしゅく', 'がっこう'],
    );
  });

  test('next to ruby that does not match, the rest is still fixed', () {
    expect(
      _fix(
        [fakeToken('合宿', 'ガッシュク', 0), fakeToken('所', 'ジョ', 2)],
        '合宿所',
        [(start: 0, end: 2, rt: 'がつしゆく'), (start: 2, end: 3, rt: 'ところ')],
      ),
      ['がっしゅく', null],
    );
  });

  test(
    'kanji by kanji, a run with nothing small is read with its neighbour',
    () {
      expect(
        _fix(
          [fakeToken('結婚', 'ケッコン', 0), fakeToken('する', 'スル', 2)],
          '結婚する',
          [(start: 0, end: 1, rt: 'けつ'), (start: 1, end: 2, rt: 'こん')],
        ),
        ['けっ', null],
      );
    },
  );

  group('blocks from the reader', () {
    test('are fixed one by one, a list per block', () async {
      final fixes = await smallKanaRubyFixBlocks(
        FakeFuriganaTokenizer({'合宿に行く': _gasshuku}),
        [
          {
            'text': '合宿に行く',
            'runs': [
              {'start': 0, 'end': 2, 'rt': 'がつしゆく'},
            ],
          },
          {
            'text': '合宿に行く',
            'runs': [
              {'start': 3, 'end': 4, 'rt': 'い'},
            ],
          },
        ],
      );
      expect(fixes, [
        ['がっしゅく'],
        [null],
      ]);
    });

    test('give null when the tokenizer cannot start', () async {
      final fixes = await smallKanaRubyFixBlocks(
        FakeFuriganaTokenizer({'合宿に行く': _gasshuku}, ready: false),
        [
          {
            'text': '合宿に行く',
            'runs': [
              {'start': 0, 'end': 2, 'rt': 'がつしゆく'},
            ],
          },
        ],
      );
      expect(fixes, isNull);
    });
  });
}
