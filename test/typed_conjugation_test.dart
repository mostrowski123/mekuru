import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/features/dictionary/data/services/typed_conjugation.dart';

void main() {
  /// The dictionary forms of [wordClass] that [typed] may come from.
  Set<String> basesOf(String typed, WordClass wordClass) => {
    for (final base in conjugationBases(typed))
      if (base.wordClass == wordClass) base.term,
  };

  void expectBase(String base, WordClass wordClass, List<String> forms) {
    for (final form in forms) {
      expect(basesOf(form, wordClass), contains(base), reason: form);
    }
  }

  test('godan verbs of every ending', () {
    for (final (base, forms) in [
      ('買う', '買わない 買います 買えば 買おう 買って 買った 買える 買われる 買わせる'),
      ('書く', '書かない 書きます 書けば 書こう 書いて 書いた 書ける 書かれる 書かせる'),
      ('泳ぐ', '泳がない 泳ぎます 泳げば 泳ごう 泳いで 泳いだ 泳げる 泳がれる 泳がせる'),
      ('話す', '話さない 話します 話せば 話そう 話して 話した 話せる 話される 話させる'),
      ('待つ', '待たない 待ちます 待てば 待とう 待って 待った 待てる 待たれる 待たせる'),
      ('死ぬ', '死なない 死にます 死ねば 死のう 死んで 死んだ 死ねる 死なれる 死なせる'),
      ('遊ぶ', '遊ばない 遊びます 遊べば 遊ぼう 遊んで 遊んだ 遊べる 遊ばれる 遊ばせる'),
      ('読む', '読まない 読みます 読めば 読もう 読んで 読んだ 読める 読まれる 読ませる'),
      ('走る', '走らない 走ります 走れば 走ろう 走って 走った 走れる 走られる 走らせる'),
    ]) {
      expectBase(base, WordClass.godan, forms.split(' '));
    }
  });

  test('ichidan verbs', () {
    expectBase('食べる', WordClass.ichidan, [
      '食べない',
      '食べなかった',
      '食べなければ',
      '食べずに',
      '食べます',
      '食べませんでした',
      '食べたい',
      '食べたくなかった',
      '食べたがる',
      '食べなさい',
      '食べすぎた',
      '食べながら',
      '食べそう',
      '食べそうな',
      '食べやすい',
      '食べれば',
      '食べよう',
      '食べろ',
      '食べて',
      '食べたら',
      '食べたり',
      '食べられる',
      '食べれる',
      '食べさせられたくなかった',
      '食べ',
    ]);
  });

  test('endings joined to the te-form', () {
    expectBase('待つ', WordClass.godan, [
      '待っている',
      '待ってる',
      '待っていました',
      '待ってください',
      '待って下さい',
      '待ってしまった',
      '待っちゃった',
      '待っておく',
      '待ってみたい',
      '待ってきた',
      '待っても',
      '待ってほしい',
    ]);
    expectBase('読む', WordClass.godan, ['読んでいた', '読んでる', '読んじゃう', '読んでも']);
  });

  test('only 行く and its spellings take って', () {
    for (final (form, base) in [
      ('行って', '行く'),
      ('いった', 'いく'),
      ('持っていった', '持っていく'),
    ]) {
      expectBase(base, WordClass.godan, [form]);
    }
    expect(basesOf('書って', WordClass.godan), isNot(contains('書く')));
  });

  test('する, 来る and the nouns する joins', () {
    expectBase('する', WordClass.suru, [
      'した',
      'しない',
      'せずに',
      'しよう',
      'すれば',
      'される',
      'させられた',
    ]);
    expectBase('勉強', WordClass.suruNoun, [
      '勉強する',
      '勉強した',
      '勉強したい',
      '勉強していました',
      '勉強できる',
      '勉強できない',
      '勉強できました',
    ]);
    expectBase('来る', WordClass.kuru, ['来た', '来ない', '来られる', '来れば']);
    expectBase('くる', WordClass.kuru, ['きた', 'こない', 'こられる', 'くれば', 'こよう']);
  });

  test('adjectives', () {
    expectBase('高い', WordClass.iAdjective, [
      '高く',
      '高くない',
      '高くなかった',
      '高くて',
      '高かった',
      '高かったら',
      '高ければ',
      '高さ',
      '高そう',
      '高すぎる',
      '高くなった',
    ]);
    expectBase('かっこいい', WordClass.iAdjective, ['かっこよかった']);
    expectBase('静か', WordClass.naAdjective, ['静かな', '静かに']);
  });

  test('forms that are often words of their own are marked weak', () {
    bool isWeak(String typed, String base) => conjugationBases(
      typed,
    ).where((b) => b.term == base).every((b) => b.isWeak);
    // はなし is 話 far more often than the stem of 話す.
    expect(isWeak('はなし', 'はなす'), isTrue);
    expect(isWeak('かえ', 'かう'), isTrue);
    expect(isWeak('はなした', 'はなす'), isFalse);
    expect(isWeak('かえる', 'かう'), isFalse);
  });

  test('a word that is no conjugation has no strong base', () {
    for (final word in ['犬', 'た', 'ねこ', 'テレビ']) {
      expect(
        conjugationBases(word).where((b) => !b.isWeak),
        isEmpty,
        reason: word,
      );
    }
  });
}
