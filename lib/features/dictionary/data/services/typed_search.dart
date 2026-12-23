/// Works out what the dictionary search screen looks up for typed text, and
/// where it lists the words it finds. Flutter-free so it stays unit-testable.
library;

import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/core/utils/japanese_text.dart';
import 'package:mekuru/features/dictionary/data/services/part_of_speech_resolver.dart';
import 'package:mekuru/features/dictionary/data/services/prefix_query_bounds.dart';
import 'package:mekuru/features/dictionary/data/services/romaji_converter.dart';
import 'package:mekuru/features/dictionary/data/services/typed_conjugation.dart';

/// A word as the user sees it: rows that share both strings are one card.
typedef WordKey = (String expression, String reading);

/// The word [entry] is a row of.
WordKey wordOf(DictionaryEntry entry) => (entry.expression, entry.reading);

/// Where a typed search lists a word, best first. A word found in several
/// ways takes the first; within a tier the more common word leads.
enum SearchTier {
  /// Spelled the way it was typed.
  typedSpelling,

  /// Read the way it was typed. Romaji names no kana script and often leaves
  /// long vowels out, so every spelling of it counts, and so does the very
  /// common translation when the input is an English word too ("go").
  typedReading,

  /// The input in the other kana script or letter case, or the word the
  /// input is conjugated from.
  otherForm,

  /// The input with the long vowel it may have left out (がっこ → がっこう).
  longVowelGuess,

  /// Defined by the English word that was typed.
  translation,

  /// Starts with the input.
  halfTyped,

  /// One word of the sentence that was typed or pasted, in its order there.
  sentenceWord,

  /// One kanji of the input.
  singleKanji,

  /// Has the English word somewhere in a definition.
  mention,
}

/// Alternate kana readings tried for an ambiguous romaji query (renai → れない
/// + れんあい). Each fans out into katakana, long-vowel-collapsed and
/// trailing-う variants, up to ~6 terms per reading, and every term widens the
/// exact and prefix queries, so keep this small.
const _maxRomajiReadings = 4;

/// What to look up for one typed text.
class TypedSearch {
  TypedSearch._(
    this._tiers,
    this._conjugations, {
    required this.prefixes,
    required this.readsAsRomaji,
  });

  /// [term] has been through [foldSearchInput]. [asTyped] is the input with the
  /// punctuation that [term] left out: a few headwords have it (君の名は。).
  factory TypedSearch(String term, {required String asTyped}) {
    final isRomaji = RomajiConverter.isRomaji(term);
    final readings = <String>{};
    final partialReadings = <String>{};
    // English words that merely start like romaji ("world" → を + "rld")
    // must not plant their partial reading anywhere.
    if (isRomaji && RomajiConverter.isConvertiblePrefix(term)) {
      (RomajiConverter.isComplete(term) ? readings : partialReadings).addAll(
        RomajiConverter.convertAll(
          term,
          maxCandidates: _maxRomajiReadings,
        ).where((reading) => reading.isNotEmpty),
      );
    } else if (!isRomaji) {
      readings.addAll([term, katakanaToHiragana(term)]);
    }
    final spellings = _withKatakana(readings);

    // Kana runes are BMP, so length equals rune count for kana-only terms.
    // Single kana get no guess: completing ほ to ほう floods the results with
    // more-frequent ほう words above every as-typed ほ word.
    final longVowelGuesses = <String>{
      for (final t in spellings)
        if (isKanaOnly(t) &&
            t.length >= 2 &&
            RomajiConverter.endsInLongVowelStarter(t))
          '$tう',
    };

    // Trailing-particle spelling: greetings pronounced …わ are written
    // with the topic particle は (こんにちわ → こんにちは, それでわ →
    // それでは). Length-gated to 4+ kana: for short romaji like
    // "niwa"/"dewa" the typed word is real (庭, 出羽) and the は-variant is a
    // different, often very frequent entry (には, では) that would crowd it
    // out.
    final particleSpellings = <String>{
      for (final t in spellings)
        if (isKanaOnly(t) && t.length >= 4 && t.endsWith('わ'))
          '${t.substring(0, t.length - 1)}は',
    };

    final inOtherLetters = letterVariants(term);
    final tiers = <String, SearchTier>{};
    void assign(Iterable<String> terms, SearchTier tier) {
      for (final t in terms) {
        tiers.putIfAbsent(t, () => tier);
      }
    }

    assign([
      ..._widthVariants(term),
      ..._widthVariants(asTyped),
    ], SearchTier.typedSpelling);
    // An abbreviation in the other letter case ("it" → ＩＴ) is no closer to
    // romaji than a translation is.
    assign(
      inOtherLetters,
      isRomaji ? SearchTier.translation : SearchTier.otherForm,
    );
    assign([
      ...spellings,
      ...particleSpellings,
    ], isRomaji ? SearchTier.typedReading : SearchTier.otherForm);
    assign(
      _withKatakana(longVowelGuesses),
      isRomaji ? SearchTier.typedReading : SearchTier.longVowelGuess,
    );
    assign([
      for (final rune in term.runes)
        if (isKanji(rune)) String.fromCharCode(rune),
    ], SearchTier.singleKanji);

    final conjugations = <String, List<ConjugationBase>>{};
    for (final reading in readings) {
      for (final base in conjugationBases(reading)) {
        (conjugations[base.term] ??= []).add(base);
      }
    }

    return TypedSearch._(
      tiers,
      conjugations,
      prefixes: {
        ...inOtherLetters,
        ...spellings,
        ..._withKatakana(partialReadings),
      },
      readsAsRomaji: isRomaji && readings.isNotEmpty,
    );
  }

  /// Every spelling worth an exact match and where its words go: the input
  /// itself, its kana readings (every plausible reading of an ambiguous romaji
  /// query), the other kana script and, because loanwords are stored in
  /// katakana (expression AND reading), long-vowel-collapsed katakana, so
  /// phonetic spellings reach the ー orthography (kaado → かあど → カアド →
  /// カード).
  final Map<String, SearchTier> _tiers;

  /// The dictionary forms the input may be conjugated from.
  final Map<String, List<ConjugationBase>> _conjugations;

  /// What half-typed words start with. Leaves out long-vowel guesses, which
  /// start with the term anyway, and particle spellings, which are other
  /// words. Adds readings cut off mid-syllable ("tabesh" → たべ). Those get no
  /// exact match: "ship" → し would list dozens of homophones ahead of its
  /// translation, and "water" → わて what that is conjugated from (割る).
  final Set<String> prefixes;

  /// The whole input is romaji, so it names a Japanese word even when it is an
  /// English one too.
  final bool readsAsRomaji;

  /// The spellings and readings to look up for [place].
  Set<String> get terms => {..._tiers.keys, ..._conjugations.keys};

  /// Where the words in [rows] go. Words that only match a conjugation they
  /// do not have are left out. [classTaggedIds] are the dictionaries that say
  /// how their words conjugate.
  Map<WordKey, SearchTier> place(
    Map<WordKey, List<DictionaryEntry>> rows, {
    required Set<int> classTaggedIds,
  }) {
    final tiers = <WordKey, SearchTier>{};
    void put(WordKey word, SearchTier tier) {
      final current = tiers[word];
      if (current == null || tier.index < current.index) tiers[word] = tier;
    }

    for (final word in rows.keys) {
      final (expression, reading) = word;
      if (_tiers[expression] case final tier?) put(word, tier);
      if (_tiers[reading] case final tier?) {
        put(
          word,
          tier == SearchTier.typedSpelling ? SearchTier.typedReading : tier,
        );
      }
    }

    final foundAsTyped = tiers.values.any(
      (tier) => tier.index <= SearchTier.typedReading.index,
    );
    for (final MapEntry(key: word, value: entries) in rows.entries) {
      final (expression, reading) = word;
      final bases = [...?_conjugations[expression], ...?_conjugations[reading]];
      if (bases.any(
        (base) =>
            !(base.isWeak && foundAsTyped) &&
            _conjugatesAs(entries, base, classTaggedIds),
      )) {
        put(word, SearchTier.otherForm);
      }
    }
    return tiers;
  }
}

/// Whether the word of [entries] conjugates the way [base] needs it to.
bool _conjugatesAs(
  List<DictionaryEntry> entries,
  ConjugationBase base,
  Set<int> classTaggedIds,
) {
  if (base.wordClass.ruleTag case final ruleTag?) {
    final tagged = entries.where(
      (e) => classTaggedIds.contains(e.dictionaryId),
    );
    return tagged.isEmpty ||
        tagged.any((e) => e.rules.split(' ').any((r) => r.startsWith(ruleTag)));
  }

  // Nouns and な-adjectives have no rule, unlike a verb that ends in する
  // itself (愛する). JMdict names them in its other tags, Jitendex nowhere.
  final partsOfSpeech = {
    for (final entry in entries)
      if (entry.rules.isEmpty)
        for (final part in PartOfSpeechResolver.resolve(entry))
          part.localizationKey,
  };
  if (partsOfSpeech.contains(base.wordClass.partOfSpeech)) return true;
  if (partsOfSpeech.isNotEmpty || entries.any((e) => e.rules.isNotEmpty)) {
    return false;
  }
  // Short kana left over from a verb is a word by accident: はな from
  // はなした.
  return base.term.length > 2 || base.term.runes.any(isKanji);
}

/// Whether [word] is an English word, the headword of an English-Japanese
/// dictionary, rather than a Japanese word written in Latin letters. Those
/// have kana (Ｔシャツ), a kana reading (ＣＤ, シーディー), or at least the full-width
/// letters Japanese dictionaries use (ＢＢＱ).
bool isEnglishHeadword(WordKey word) {
  final (expression, reading) = word;
  return latinLetterPattern.hasMatch(expression) &&
      !_japaneseOrFullWidth.hasMatch(expression) &&
      !_japaneseOrFullWidth.hasMatch(reading);
}

/// [isEnglishHeadword] on the columns of a row, in SQL.
const isEnglishHeadwordSql =
    "(expression GLOB '*[A-Za-z]*' "
    "AND expression NOT GLOB '*[$_japaneseOrFullWidthRange]*' "
    "AND reading NOT GLOB '*[$_japaneseOrFullWidthRange]*')";

const _japaneseOrFullWidthRange = '\u3005-\u9FFF\uFF01-\uFF9F';
final _japaneseOrFullWidth = RegExp('[$_japaneseOrFullWidthRange]');

/// [term] in each letter case and width.
Set<String> letterVariants(String term) => {
  for (final variant in {...prefixSearchVariants(term), ..._mixedCases(term)})
    ..._widthVariants(variant),
};

/// A Japanese [term] with a few Latin letters, in every mix of capitals: the
/// one in the dictionary cannot be guessed (iPS細胞, DoS攻撃). A word that is
/// Latin from start to end is found through its definition instead (iPhone).
Iterable<String> _mixedCases(String term) {
  // Every letter doubles the spellings, and each is a query of its own when
  // words that start with it are looked for.
  const maxLetters = 5;
  final letters = latinLetterPattern.allMatches(term).length;
  if (letters == 0 ||
      letters > maxLetters ||
      !japaneseRunPattern.hasMatch(term)) {
    return const [];
  }
  var spellings = [''];
  for (final character in term.split('')) {
    final cases = latinLetterPattern.hasMatch(character)
        ? {character.toLowerCase(), character.toUpperCase()}
        : {character};
    spellings = [
      for (final spelling in spellings)
        for (final letter in cases) '$spelling$letter',
    ];
  }
  return spellings;
}

/// [term] in both letter widths: dictionaries store Ｔシャツ and １人, a
/// keyboard types Tシャツ and 1人. The hyphen is narrow even among wide letters
/// in most headwords (Ｊ-ＰＯＰ), but not in all.
Set<String> _widthVariants(String term) {
  final wide = toFullWidthLatin(term);
  return {term, wide, wide.replaceAll('－', '-')};
}

/// [terms], and of every kana term its katakana form with and without long
/// vowels collapsed.
Set<String> _withKatakana(Set<String> terms) => {
  ...terms,
  for (final katakana
      in terms.where(isKanaOnly).map(RomajiConverter.hiraganaToKatakana)) ...[
    katakana,
    RomajiConverter.collapseKatakanaLongVowels(katakana),
  ],
};
