import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/features/dictionary/data/services/sentence_words.dart';
import 'package:mekuru/features/dictionary/data/services/typed_search.dart';
import 'package:mekuru/features/reader/data/services/mecab_service.dart';

/// Tokens as MeCab gives them: surface, dictionary form, reading, class.
List<TokenInfo> tokensOf(List<(String, String, String, String)> tokens) {
  var start = 0;
  return [
    for (final (surface, dictionaryForm, reading, pos) in tokens)
      TokenInfo(
        surface: surface,
        dictionaryForm: dictionaryForm,
        reading: reading,
        pos: pos,
        startInText: (start += surface.length) - surface.length,
      ),
  ];
}

void main() {
  List<String> pick(List<TokenInfo> tokens, Map<WordKey, int> dictionary) => [
    for (final word in SentenceWords(
      tokens,
    ).pick(dictionary.keys.toSet(), (word) => dictionary[word]!))
      word.$1,
  ];

  final today = [
    ('今日', '今日', 'キョウ', '名詞'),
    ('は', 'は', 'ハ', '助詞'),
    ('学校', '学校', 'ガッコウ', '名詞'),
    ('に', 'に', 'ニ', '助詞'),
    ('行き', '行く', 'イキ', '動詞'),
    ('まし', 'ます', 'マシ', '助動詞'),
    ('た', 'た', 'タ', '助動詞'),
  ];

  test('lists the words in order, without particles and verb endings', () {
    expect(
      pick(tokensOf(today), {
        ('学校', 'がっこう'): 300,
        ('今日', 'きょう'): 200,
        ('行く', 'いく'): 20,
        ('は', ''): 1,
        ('に', ''): 2,
        ('た', ''): 3,
      }),
      ['今日', '学校', '行く'],
    );
  });

  test('今日は is not the greeting when it is not read as one', () {
    expect(pick(tokensOf(today), {('今日は', 'こんにちは'): 900, ('今日', 'きょう'): 200}), [
      '今日',
    ]);
  });

  test('keeps an expression of several words whole', () {
    expect(
      pick(
        tokensOf([
          ('気', '気', 'キ', '名詞'),
          ('に', 'に', 'ニ', '助詞'),
          ('なり', 'なる', 'ナリ', '動詞'),
          ('ます', 'ます', 'マス', '助動詞'),
        ]),
        {('気', 'き'): 100, ('気になる', 'きになる'): 900, ('なる', ''): 10},
      ),
      ['気になる'],
    );
  });

  test('takes the reading of the sentence, then the most common word', () {
    const words = {('人', 'じん'): 50, ('人', 'ひと'): 90};
    expect(
      SentenceWords(
        tokensOf([('人', '人', 'ヒト', '名詞')]),
      ).pick(words.keys.toSet(), (word) => words[word]!),
      [('人', 'ひと')],
    );
    expect(
      pick(tokensOf([('いる', 'いる', 'イル', '動詞')]), {
        ('要る', 'いる'): 400,
        ('居る', 'いる'): 20,
      }),
      ['居る'],
    );
  });

  test('two short tokens that sound like a word are not that word', () {
    expect(
      pick(tokensOf([('い', 'いる', 'イ', '動詞'), ('た', 'た', 'タ', '助動詞')]), {
        ('板', 'いた'): 500,
        ('居る', 'いる'): 20,
      }),
      ['居る'],
    );
  });

  test('sounding like a word is enough only for a phrase', () {
    expect(
      pick(
        tokensOf([
          ('持っ', '持つ', 'モッ', '動詞'),
          ('ていこ', 'ていく', 'テイコ', '動詞'),
          ('う', 'う', 'ウ', '助動詞'),
        ]),
        {('抵抗', 'ていこう'): 900, ('持つ', 'もつ'): 90},
      ),
      ['持つ'],
    );
    expect(
      pick(
        tokensOf([
          ('こと', 'こと', 'コト', '名詞'),
          ('が', 'が', 'ガ', '助詞'),
          ('ある', 'ある', 'アル', '動詞'),
        ]),
        {('事', 'こと'): 9, ('事がある', 'ことがある'): 900},
      ),
      ['事がある'],
    );
  });

  test('undoes an ending the way MeCab does', () {
    expect(
      pick(tokensOf([('遊ん', '遊ぶ', 'アソン', '動詞'), ('だ', 'だ', 'ダ', '助動詞')]), {
        ('遊む', 'すさむ'): 90000,
        ('遊ぶ', 'あそぶ'): 900,
      }),
      ['遊ぶ'],
    );
    expect(
      pick(tokensOf([('いこ', 'いく', 'イコ', '動詞'), ('う', 'う', 'ウ', '助動詞')]), {
        ('憩う', 'いこう'): 30000,
        ('行く', 'いく'): 20,
      }),
      ['行く'],
    );
  });

  test('finds words with Latin letters', () {
    expect(
      pick(tokensOf([('iPhone', 'iPhone', '', '名詞')]), {
        ('ｉＰｈｏｎｅ', 'アイフォーン'): 900,
      }),
      ['ｉＰｈｏｎｅ'],
    );
  });

  test('does not join words across punctuation, and lists each once', () {
    final tokens = tokensOf([
      ('日', '日', 'ヒ', '名詞'),
      ('、', '、', '、', '記号'),
      ('本', '本', 'ホン', '名詞'),
      ('、', '、', '、', '記号'),
      ('本', '本', 'ホン', '名詞'),
    ]);
    expect(pick(tokens, {('日本', 'にほん'): 1, ('日', 'ひ'): 2, ('本', 'ほん'): 3}), [
      '日',
      '本',
    ]);
  });
}
