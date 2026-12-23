/// Pure helpers that judge how well an entry's English definitions answer an
/// English search. Flutter-free so they stay unit-testable.
library;

import 'dart:math' as math;

/// How an English search term matched the definitions of an entry.
class GlossMatch {
  const GlossMatch({
    required this.cost,
    required this.isWholeGloss,
    required this.isHeadline,
    required this.hasWholeWord,
  });

  /// A definition that only shares its word stem with the search: the text
  /// index finds "happy" for "happiness".
  static const stemOnly = GlossMatch(
    cost: 6,
    isWholeGloss: false,
    isHeadline: false,
    hasWholeWord: false,
  );

  /// How far the best definition is from being the word itself, 0 for the
  /// first definition of the first sense. Each point halves the entry's
  /// standing: at cost 1 a word needs to be twice as common to rank level.
  final double cost;

  /// The term is a whole definition ("ship"), not a part of a longer one
  /// ("cargo ship").
  final bool isWholeGloss;

  /// The term is the first definition of the first sense.
  final bool isHeadline;

  /// The definition has the term as it is, not only a longer word that starts
  /// with it.
  final bool hasWholeWord;

  /// The rank of a word as a translation, from its frequency [rank]: a side
  /// meaning of a common word and the main meaning of a rarer one can be
  /// equally good answers. やる is far more common than 食べる, but "to eat" is
  /// its seventh sense.
  double effectiveRank(int? rank) {
    // Among the very first ranks (は, の, する) frequency says nothing about
    // the translation. A word the list does not have is a rare one.
    const highestRank = 100;
    const missingRank = 200000;
    return math.max(rank ?? missingRank, highestRank) *
        math.pow(2, cost).toDouble();
  }
}

const _articles = ['the ', 'a ', 'an '];

/// What may stand before a word in a definition that is nothing but the word:
/// "to eat", "to get angry", "the sun".
const _leadIns = ['to be ', 'to get ', 'to become ', 'to ', ..._articles];

/// What stands before and after a word in the stored definitions (one per
/// line) when a whole definition is that word: a line break, a lead-in, or a
/// note ("(mountain) pass", "water (esp. cool or cold)"). For finding rows in
/// SQL; [matchGloss] judges them, and knows a few rarer forms.
final wholeGlossStarts = ['\n', for (final l in _leadIns) '\n$l', ') '];
const wholeGlossEnds = ['\n', ' ('];

/// The English [input] as definitions are stored, null when it has no letter
/// or digit to search for.
String? normalizeEnglish(String input) => _wordCharacter.hasMatch(input)
    ? input.trim().toLowerCase().replaceAll(_spaces, ' ')
    : null;

/// What each step away from the first definition costs. Measured on JMdict
/// and Jitendex with 158 everyday words; the exact values matter little.
const _senseCost = 2.0;
const _glossCost = 1.25;
const _extraWordCost = 2.0;
const _halfTypedCost = 4.0;
const _baseFormCost = 1.0;

/// Definitions past this many say little about the word.
const _maxGlosses = 40;

/// Finds [term] or one of its [baseForms] ([englishBaseForms]) in [searchText]
/// (lowercase, one definition per line), the text of an entry's sense number
/// [sense]. The last word of [term] may still be half typed. Null when neither
/// is in it.
GlossMatch? matchGloss(
  String searchText, {
  required int sense,
  required String term,
  required List<String> baseForms,
}) {
  final candidates = [
    (term, 0.0),
    for (final base in baseForms) (base, _baseFormCost),
  ];
  GlossMatch? best;
  final glosses = searchText.replaceAll(_usageNote, '').split('\n');
  for (final (i, gloss) in glosses.take(_maxGlosses).indexed) {
    final placeCost = i * _glossCost + (sense - 1) * _senseCost;
    // Later definitions only cost more.
    if (best != null && best.cost <= placeCost) break;
    for (final (word, wordCost) in candidates) {
      if (!gloss.contains(word)) continue;
      final phrasing = _phrasing(gloss, word, mayBeHalfTyped: word == term);
      if (phrasing == null) continue;
      final (cost: phrasingCost, :hasWholeWord) = phrasing;
      final cost = wordCost + phrasingCost + placeCost;
      if (best != null && best.cost <= cost) continue;
      best = GlossMatch(
        cost: cost,
        isWholeGloss: phrasingCost == 0,
        isHeadline: phrasingCost == 0 && i == 0 && sense == 1,
        hasWholeWord: hasWholeWord,
      );
    }
  }
  return best;
}

/// Costs 0 when [gloss] is [word] itself, more for each word around it. Null
/// when it does not hold the word.
({double cost, bool hasWholeWord})? _phrasing(
  String gloss,
  String word, {
  required bool mayBeHalfTyped,
}) {
  final bare = gloss.replaceAll(_parenthetical, ' ').trim();
  final core = bare.replaceFirst(_leadIn, '');
  if (bare == word || core == word) return (cost: 0, hasWholeWord: true);

  final padded = ' $core ';
  final start = padded.indexOf(' $word');
  if (start < 0) return null;
  final isHalfTyped = _wordCharacter.hasMatch(padded[start + 1 + word.length]);
  if (isHalfTyped && !mayBeHalfTyped) return null;
  final extraWords = _wordCount(core) - _wordCount(word);
  return (
    cost: extraWords * _extraWordCost + (isHalfTyped ? _halfTypedCost : 0),
    hasWholeWord: !isHalfTyped,
  );
}

/// What the text index may have stored the unfinished last word of [term]
/// under. It keeps words by their stem, and the stem can be shorter than what
/// was typed so far: "morning" is stored as "morn", which "morni" does not
/// find. A stem that ends in a silent e is only found with it.
List<String> stemsOfUnfinished(String term) {
  final lastWord = term.lastIndexOf(' ') + 1;
  if (!_plainWord.hasMatch(term.substring(lastWord))) return const [];
  // The longest endings that are cut off have eight letters (-ications), and
  // the last one is not typed yet.
  final shortest = math.max(lastWord + 3, term.length - 7);
  return [
    for (var end = shortest; end < term.length; end++) ...[
      term.substring(0, end),
      '${term.substring(0, end)}e',
    ],
  ];
}

int _wordCount(String text) => _wordBreaks.allMatches(text).length + 1;

/// Jitendex notes which spelling a sense is for ahead of its definitions.
final _usageNote = RegExp('〔[^〕]*〕\n?');
final _parenthetical = RegExp(r'\([^)]*\)');
final _leadIn = RegExp('^(?:${_leadIns.join('|')})');
final _article = RegExp('^(?:${_articles.join('|')})');
final _wordCharacter = RegExp(r'[\p{L}\p{N}]', unicode: true);
final _plainWord = RegExp(r'^[a-z]+$');
final _spaces = RegExp(r'\s+');
final _wordBreaks = RegExp(r'[\s/-]+');

/// The dictionary forms an English [term] may be inflected from: "dogs" →
/// dog, "ate" → eat, "the sun" → sun. Wrong guesses match no definition.
List<String> englishBaseForms(String term) {
  final bare = term.replaceFirst(_article, '');
  return {
    bare,
    if (!bare.contains(' ')) ..._uninflected(bare),
  }.where((base) => base.length > 1 && base != term).toList();
}

Iterable<String> _uninflected(String word) sync* {
  final irregular = _irregularForms[word];
  if (irregular != null) yield irregular;

  String without(int letters) => word.substring(0, word.length - letters);
  if (word.length > 4 && word.endsWith('ies')) yield '${without(3)}y';
  if (word.length > 3 && word.endsWith('es')) yield without(2);
  if (word.length > 3 && word.endsWith('s') && !word.endsWith('ss')) {
    yield without(1);
  }
  for (final ending in const ['ing', 'ed']) {
    if (word.length <= ending.length + 2 || !word.endsWith(ending)) continue;
    final stem = without(ending.length);
    yield stem;
    yield '${stem}e';
    if (stem[stem.length - 1] == stem[stem.length - 2]) {
      yield stem.substring(0, stem.length - 1);
    }
    if (ending == 'ed' && stem.endsWith('i')) {
      yield '${stem.substring(0, stem.length - 1)}y';
    }
  }
}

/// The irregular forms a learner is likely to type, listed by base form.
final Map<String, String> _irregularForms = {
  for (final MapEntry(key: base, value: forms) in const {
    'be': 'am is are was were been',
    'become': 'became',
    'begin': 'began begun',
    'bite': 'bit bitten',
    'break': 'broke broken',
    'bring': 'brought',
    'build': 'built',
    'buy': 'bought',
    'catch': 'caught',
    'child': 'children',
    'choose': 'chose chosen',
    'come': 'came',
    'die': 'dying',
    'do': 'does did done',
    'draw': 'drew drawn',
    'drink': 'drank drunk',
    'drive': 'drove driven',
    'eat': 'ate eaten',
    'fall': 'fell fallen',
    'feel': 'felt',
    'fight': 'fought',
    'find': 'found',
    'fly': 'flew flown',
    'foot': 'feet',
    'forget': 'forgot forgotten',
    'get': 'got gotten',
    'give': 'gave given',
    'go': 'goes went gone',
    'grow': 'grew grown',
    'have': 'has had',
    'hear': 'heard',
    'hide': 'hid hidden',
    'hold': 'held',
    'keep': 'kept',
    'know': 'knew known',
    'leave': 'left',
    'lend': 'lent',
    'lie': 'lying',
    'lose': 'lost',
    'make': 'made',
    'man': 'men',
    'meet': 'met',
    'mouse': 'mice',
    'pay': 'paid',
    'person': 'people',
    'ride': 'rode ridden',
    'rise': 'rose risen',
    'run': 'ran',
    'say': 'said',
    'see': 'saw seen',
    'sell': 'sold',
    'send': 'sent',
    'sing': 'sang sung',
    'sit': 'sat',
    'sleep': 'slept',
    'speak': 'spoke spoken',
    'spend': 'spent',
    'stand': 'stood',
    'steal': 'stole stolen',
    'swim': 'swam swum',
    'take': 'took taken',
    'teach': 'taught',
    'tell': 'told',
    'think': 'thought',
    'throw': 'threw thrown',
    'tooth': 'teeth',
    'understand': 'understood',
    'wake': 'woke woken',
    'wear': 'wore worn',
    'win': 'won',
    'woman': 'women',
    'write': 'wrote written',
  }.entries)
    for (final form in forms.split(' ')) form: base,
};
