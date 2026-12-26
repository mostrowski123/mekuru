/// Shared Unicode character classes and conversions for Japanese text.
/// Pure Dart (Flutter-free) so pure-logic services can use it and it stays
/// unit-testable.
///
/// The predicates deliberately differ in how inclusive "Japanese" is —
/// pick the one whose documented semantics match the call site instead of
/// widening an existing one.
library;

import 'jlpt_kanji_levels.dart';

/// Kanji in the strict sense: CJK Unified Ideographs (U+4E00–U+9FFF) and
/// Extension A (U+3400–U+4DBF). Marks like 々 are excluded.
bool isKanji(int rune) =>
    (rune >= 0x4E00 && rune <= 0x9FFF) || (rune >= 0x3400 && rune <= 0x4DBF);

/// Whether [text] is one [isKanji] character and nothing else.
bool isSingleKanji(String text) {
  final runes = text.runes;
  return runes.length == 1 && isKanji(runes.single);
}

/// Characters that carry a reading during furigana alignment: kanji plus
/// 々 (U+3005), 〆 (U+3006), ヵ (U+30F5), and ヶ (U+30F6).
///
/// Not every furigana path uses this: the Anki furigana exporter
/// deliberately treats only strict [isKanji] runs as reading-bearing.
bool isKanjiForFurigana(int rune) =>
    isKanji(rune) ||
    rune == 0x3005 ||
    rune == 0x3006 ||
    rune == 0x30F5 ||
    rune == 0x30F6;

/// Hiragana (U+3040–U+309F) or katakana (U+30A0–U+30FF, which includes the
/// prolonged sound mark ー U+30FC).
bool isKana(int rune) =>
    (rune >= 0x3040 && rune <= 0x309F) || (rune >= 0x30A0 && rune <= 0x30FF);

/// Whether [text] is kana from start to end.
bool isKanaOnly(String text) => text.isNotEmpty && text.runes.every(isKana);

/// What Japanese running text is made of, to tell real text from junk (a
/// PDF font mapped to the wrong characters): CJK punctuation and kana
/// (U+3000–U+30FF), kanji (U+4E00–U+9FFF) and full-width forms
/// (U+FF00–U+FFEF). Extension A kanji are left out: rare in real text, they
/// are what wrong mappings tend to produce.
bool isJapaneseTextChar(int rune) =>
    (rune >= 0x3000 && rune <= 0x30FF) ||
    (rune >= 0x4E00 && rune <= 0x9FFF) ||
    (rune >= 0xFF00 && rune <= 0xFFEF);

/// Katakana (U+30A0–U+30FF, which includes the prolonged sound mark ー).
bool isKatakana(int rune) => rune >= 0x30A0 && rune <= 0x30FF;

/// Hiragana (U+3040–U+309F) or the prolonged sound mark ー (U+30FC), which
/// also appears in hiragana words (らーめん).
bool isHiragana(int rune) =>
    (rune >= 0x3040 && rune <= 0x309F) || rune == 0x30FC;

/// Convert a katakana rune (U+30A1–U+30F6) to hiragana by the −0x60 offset;
/// any other rune — including the prolonged sound mark ー (U+30FC) — is
/// returned unchanged.
int katakanaRuneToHiragana(int rune) =>
    (rune >= 0x30A1 && rune <= 0x30F6) ? rune - 0x60 : rune;

/// Small kana (捨て仮名) to their full-size forms, hiragana and katakana.
const _smallToLargeKana = {
  0x3041: 0x3042, 0x3043: 0x3044, 0x3045: 0x3046, 0x3047: 0x3048, // ぁぃぅぇ
  0x3049: 0x304A, 0x3063: 0x3064, 0x3083: 0x3084, 0x3085: 0x3086, // ぉっゃゅ
  0x3087: 0x3088, 0x308E: 0x308F, 0x3095: 0x304B, 0x3096: 0x3051, // ょゎゕゖ
  0x30A1: 0x30A2, 0x30A3: 0x30A4, 0x30A5: 0x30A6, 0x30A7: 0x30A8, // ァィゥェ
  0x30A9: 0x30AA, 0x30C3: 0x30C4, 0x30E3: 0x30E4, 0x30E5: 0x30E6, // ォッャュ
  0x30E7: 0x30E8, 0x30EE: 0x30EF, 0x30F5: 0x30AB, 0x30F6: 0x30B1, // ョヮヵヶ
};

final _largeToSmallKana = {
  for (final MapEntry(:key, :value) in _smallToLargeKana.entries) value: key,
};

/// The full-size form of a small kana; any other rune unchanged.
int largeKanaFor(int rune) => _smallToLargeKana[rune] ?? rune;

/// The small form of a full-size kana such as つ or ヤ, in the same script;
/// null for a rune that has none.
int? smallKanaFor(int rune) => _largeToSmallKana[rune];

/// Convert katakana in [text] to hiragana; see [katakanaRuneToHiragana]
/// for the per-rune rule.
String katakanaToHiragana(String text) {
  final buffer = StringBuffer();
  for (final rune in text.runes) {
    buffer.writeCharCode(katakanaRuneToHiragana(rune));
  }
  return buffer.toString();
}

/// Half-width katakana block U+FF61–U+FF9D in code-point order. The voiced
/// marks ﾞ (U+FF9E) and ﾟ (U+FF9F) follow it and are folded onto the
/// preceding kana by [foldSearchInput].
const _halfWidthKatakanaToFull =
    '。「」、・ヲァィゥェォャュョッーアイウエオカキクケコサシスセソタチツテトナニヌネノハヒフヘホマミムメモヤユヨラリルレロワン';

/// Hepburn long vowels (macron or circumflex) as the doubled wapuro romaji
/// an IME expects. ō/ē take the common ou/ei spelling (学校, 先生), not the
/// rarer oo/ee.
const _longVowelRomaji = {
  'ā': 'aa',
  'ī': 'ii',
  'ū': 'uu',
  'ē': 'ei',
  'ō': 'ou',
  'â': 'aa',
  'î': 'ii',
  'û': 'uu',
  'ê': 'ei',
  'ô': 'ou',
};

/// Folds the spellings a keyboard or the clipboard can produce for the same
/// word into the form dictionaries store: half-width katakana → full-width,
/// full-width Latin and the ideographic space → ASCII, combining or spacing
/// (semi-)voiced marks → the precomposed kana, curly apostrophes → ', and
/// macron/circumflex vowels → doubled romaji. Anything else passes through.
String foldSearchInput(String text) {
  final out = <int>[];
  for (final rune in text.runes) {
    if (rune >= 0xFF01 && rune <= 0xFF5E) {
      out.add(rune - 0xFEE0);
    } else if (rune == 0x3000) {
      out.add(0x20);
    } else if (rune >= 0xFF61 && rune <= 0xFF9D) {
      out.add(_halfWidthKatakanaToFull.codeUnitAt(rune - 0xFF61));
    } else if (rune == 0xFF9E || rune == 0x3099 || rune == 0x309B) {
      if (!_voiceLastKana(out, 1)) out.add(rune);
    } else if (rune == 0xFF9F || rune == 0x309A || rune == 0x309C) {
      if (!_voiceLastKana(out, 2)) out.add(rune);
    } else if (rune == 0x2018 || rune == 0x2019 || rune == 0x02BC) {
      out.add(0x27);
    } else if (rune >= 0xC0 && rune <= 0x17F) {
      // Latin-1 and Extended-A: where the long vowels live.
      final doubled = _longVowelRomaji[String.fromCharCode(rune).toLowerCase()];
      out.addAll(doubled?.codeUnits ?? [rune]);
    } else {
      out.add(rune);
    }
  }
  return String.fromCharCodes(out);
}

/// [text], after [foldSearchInput], without what a copied phrase brings along:
/// invisible characters, the quotes, brackets and sentence marks around it, and
/// the spaces and line breaks between Japanese characters. Marks inside it stay, and so do the
/// ones that are part of a spelling (ー, 々, the hyphen of "ka-", C++).
String withoutOuterPunctuation(String text) => text
    .replaceAll(invisibleCharactersPattern, '')
    .replaceAll(_outerPunctuation, '')
    .replaceAll(_spaceInJapanese, '');

/// Invisible characters found in books and copied text. MeCab and dictionary
/// lookups trip over them.
final invisibleCharactersPattern = RegExp(
  '[\u200B\u200C\u200D\uFEFF\u00AD\u2060\u200E\u200F\u202A-\u202E]',
);

/// A plain Latin letter, as a keyboard types it.
final latinLetterPattern = RegExp('[a-zA-Z]');

const _punctuation =
    r"""[\s、。「」『』【】〈〉《》〔〕“”„«»…‥〜~・,.:;!?"'()\[\]{}<>*_=|/\\]""";
final _outerPunctuation = RegExp('^$_punctuation+|$_punctuation+\$');
final _spaceInJapanese = RegExp(
  r'(?<=[\u3000-\u30FF\u3400-\u9FFF])\s+|\s+(?=[\u3000-\u30FF\u3400-\u9FFF])',
);

/// The Latin letters, digits and punctuation of [text] in full width, the way
/// dictionaries store them in headwords (Ｔシャツ, １人). Undoes that part of
/// [foldSearchInput]; anything else passes through.
String toFullWidthLatin(String text) => String.fromCharCodes([
  for (final rune in text.runes)
    rune >= 0x21 && rune <= 0x7E ? rune + 0xFEE0 : rune,
]);

/// Replaces the kana at the end of [out] with its (semi-)voiced form, which
/// sits [offset] code points up the kana block. Returns false when there is
/// no kana to voice, so the caller can keep the mark as typed.
bool _voiceLastKana(List<int> out, int offset) {
  if (out.isEmpty || !isKana(out.last)) return false;
  final prev = out.last;
  out.last = switch (prev) {
    0x3046 => 0x3094, // う → ゔ: not adjacent in the block
    0x30A6 => 0x30F4, // ウ → ヴ
    _ => prev + offset,
  };
  return true;
}

/// Matches runs of Japanese text: hiragana (U+3040–U+309F), katakana
/// (U+30A0–U+30FF, including ー), kanji (CJK Unified Ideographs and
/// Extension A), and the iteration mark 々 (U+3005).
final RegExp japaneseRunPattern = RegExp(
  r'[\u3040-\u309F\u30A0-\u30FF\u4E00-\u9FFF\u3400-\u4DBF\u3005]+',
);

/// Matches a single character MeCab reliably segments and annotates: kana,
/// kanji, and the 々/〆 marks. Deliberately narrower than
/// [japaneseRunPattern]: it excludes the standalone prolonged sound mark ー
/// and the iteration marks ゝゞヽヾ, which can survive as unannotated
/// unknown tokens even with MeCab up, so segmentation-repair heuristics
/// must not treat them as evidence of healthy Japanese output.
final RegExp mecabAnnotatedCharPattern = RegExp(r'[々〆ぁ-ゖァ-ヺ㐀-䶿一-鿿]');

/// Kanji with two code points: the form keyboards and WaniKani use (嘘) to the
/// form many publishers print (噓). These are the 29 kanji whose shape
/// JIS X 0208 simplified in 1983 and 9 of the 10 that JIS X 0213 added in
/// 2004. The tenth, U+20B9F for 叱, is outside [isKanji].
const _typedToPrintedKanji = {
  0x5516: 0x555E, 0x7114: 0x7130, 0x9D0E: 0x9DD7, // 唖啞 焔焰 鴎鷗
  0x565B: 0x5699, 0x4FA0: 0x4FE0, 0x8EAF: 0x8EC0, // 噛嚙 侠俠 躯軀
  0x9E78: 0x9E7C, 0x9EB9: 0x9EB4, 0x5C61: 0x5C62, // 鹸鹼 麹麴 屡屢
  0x7E4D: 0x7E61, 0x848B: 0x8523, 0x91A4: 0x91AC, // 繍繡 蒋蔣 醤醬
  0x8749: 0x87EC, 0x63BB: 0x6414, 0x9A28: 0x9A52, // 蝉蟬 掻搔 騨驒
  0x7BAA: 0x7C1E, 0x63B4: 0x6451, 0x586B: 0x5861, // 箪簞 掴摑 填塡
  0x985B: 0x985A, 0x7977: 0x79B1, 0x6D9C: 0x7006, // 顛顚 祷禱 涜瀆
  0x56A2: 0x56CA, 0x6E8C: 0x6F51, 0x9197: 0x91B1, // 嚢囊 溌潑 醗醱
  0x982C: 0x9830, 0x9EBA: 0x9EB5, 0x83B1: 0x840A, // 頬頰 麺麵 莱萊
  0x874B: 0x881F, 0x6505: 0x6522, 0x5036: 0x4FF1, // 蝋蠟 攅攢 倶俱
  0x5265: 0x525D, 0x5451: 0x541E, 0x5618: 0x5653, // 剥剝 呑吞 嘘噓
  0x598D: 0x59F8, 0x5C4F: 0x5C5B, 0x5E76: 0x5E77, // 妍姸 屏屛 并幷
  0x75E9: 0x7626, 0x7E4B: 0x7E6B, // 痩瘦 繋繫
};

final _printedToTypedKanji = {
  for (final MapEntry(:key, :value) in _typedToPrintedKanji.entries) value: key,
};

final _otherKanjiForm = {..._typedToPrintedKanji, ..._printedToTypedKanji};

/// [text] with every kanji in the form keyboards use (噓 as 嘘). The length
/// stays the same, so offsets into the two match.
String withTypedKanji(String text) => String.fromCharCodes([
  for (final unit in text.codeUnits) _printedToTypedKanji[unit] ?? unit,
]);

/// Whether [surface] contains a kanji harder than JLPT [level] (5 = N5 …
/// 1 = N1). Kanji absent from [jlptKanjiLevel] in both their forms are
/// non-joyo and count as the hardest (0); the repetition mark 々 inherits the
/// preceding kanji.
/// The whole word qualifies when ANY of its kanji is above the threshold,
/// so mixed-level words keep their furigana readable end to end.
bool wordNeedsFuriganaAboveLevel(String surface, int level) {
  int? previousLevel;
  for (final rune in surface.runes) {
    if (!isKanjiForFurigana(rune)) {
      previousLevel = null;
      continue;
    }
    final runeLevel = rune == 0x3005
        ? (previousLevel ?? 0)
        : (jlptKanjiLevel[rune] ?? jlptKanjiLevel[_otherKanjiForm[rune]] ?? 0);
    previousLevel = runeLevel;
    if (runeLevel < level) return true;
  }
  return false;
}

/// Whether [surface] contains a kanji that is not in [knownKanji] (a set of
/// runes, e.g. the kanji a WaniKani user has reached a given SRS stage on) in
/// either of its forms.
/// Only strict [isKanji] runes count: 々 needs no verdict of its own (the
/// kanji it repeats already decided), and 〆ヵヶ are never learning-app
/// subjects (一ヶ月 with 一 and 月 known must stay bare). Kana-only words never
/// qualify. As with [wordNeedsFuriganaAboveLevel], a single unknown kanji
/// flags the whole word so its reading stays readable end to end.
bool wordHasUnknownKanji(String surface, Set<int> knownKanji) =>
    surface.runes.any(
      (rune) =>
          isKanji(rune) &&
          !knownKanji.contains(rune) &&
          !knownKanji.contains(_otherKanjiForm[rune]),
    );
