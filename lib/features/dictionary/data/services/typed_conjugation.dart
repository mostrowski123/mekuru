/// Finds the dictionary words a typed, conjugated form may come from, for the
/// dictionary search screen. Flutter-free so it stays unit-testable.
///
/// The reader's tapped words go through `deinflection.dart` instead. That one
/// also joins tokens into compounds, where every extra guess can make a false
/// word, so it knows fewer endings. Here each guess carries the [WordClass] it
/// needs, and the search drops a dictionary word of any other class.
library;

/// How a word conjugates.
enum WordClass {
  ichidan(ruleTag: 'v1'),
  godan(ruleTag: 'v5'),
  suru(ruleTag: 'vs'),
  kuru(ruleTag: 'vk'),
  iAdjective(ruleTag: 'adj-i'),

  /// A noun that する turns into a verb (勉強). Dictionaries list the noun.
  suruNoun(partOfSpeech: 'suruVerb'),

  /// A word that takes な (静か).
  naAdjective(partOfSpeech: 'naAdjective'),

  // Never dictionary words: endings that further endings attach to.
  teForm,
  taForm,
  masuForm;

  const WordClass({this.ruleTag, this.partOfSpeech});

  /// How Yomitan dictionaries name the class in an entry's `rules`, null for
  /// one they do not list there.
  final String? ruleTag;

  /// What `PartOfSpeechResolver` calls a class that has no [ruleTag].
  final String? partOfSpeech;

  bool get _isDictionaryWord => ruleTag != null || partOfSpeech != null;
}

/// A dictionary form that a typed word may be a conjugation of.
class ConjugationBase {
  const ConjugationBase(this.term, this.wordClass, {required this.isWeak});

  final String term;
  final WordClass wordClass;

  /// True when the form is more often a word of its own: はなし is 話 before
  /// it is the stem of 話す. Only worth showing when nothing is spelled or
  /// read the way it was typed.
  final bool isWeak;
}

/// Every dictionary form [typed] may be a conjugation of. Most are not real
/// words, so the caller looks them up and checks the class.
List<ConjugationBase> conjugationBases(String typed) {
  // Each state is a shorter form and the class its ending needs it to be. A
  // null class is the typed word itself, which may be anything.
  final isWeak = <(String, WordClass?), bool>{(typed, null): false};
  final pending = <(String, WordClass?)>[(typed, null)];

  while (pending.isNotEmpty) {
    final state = pending.removeLast();
    final (form, wordClass) = state;
    for (final rule in _rules) {
      if (wordClass != null && rule.formClass != wordClass) continue;
      if (!form.endsWith(rule.suffix)) continue;
      final base =
          form.substring(0, form.length - rule.suffix.length) + rule.ending;
      // No verb or adjective is one kana long, but a する-noun can be one
      // kanji (愛する).
      if (base.length < (rule.ending.isEmpty ? 1 : 2)) continue;
      final next = (base, rule.baseClass);
      final weak = isWeak[state]! || rule.isWeak;
      final known = isWeak[next];
      if (known == null || (known && !weak)) {
        isWeak[next] = weak;
        pending.add(next);
      }
    }
  }

  return [
    for (final MapEntry(key: (term, wordClass), value: weak) in isWeak.entries)
      if (wordClass != null && wordClass._isDictionaryWord && term != typed)
        ConjugationBase(term, wordClass, isWeak: weak),
  ];
}

/// Takes [suffix] off a form and puts [ending] on, giving a [baseClass] word.
class _Rule {
  const _Rule(
    this.suffix,
    this.ending,
    this.baseClass, {
    this.formClass,
    this.isWeak = false,
  });

  final String suffix;
  final String ending;
  final WordClass baseClass;

  /// What the conjugated form itself conjugates as (食べない as an adjective),
  /// null when nothing attaches to it.
  final WordClass? formClass;

  final bool isWeak;
}

final List<_Rule> _rules = [
  // ── Verbs ────────────────────────────────────────────────────────
  for (final (u, a, i, e, o, te, ta) in const [
    ('う', 'わ', 'い', 'え', 'お', 'って', 'った'),
    ('く', 'か', 'き', 'け', 'こ', 'いて', 'いた'),
    ('ぐ', 'が', 'ぎ', 'げ', 'ご', 'いで', 'いだ'),
    ('す', 'さ', 'し', 'せ', 'そ', 'して', 'した'),
    ('つ', 'た', 'ち', 'て', 'と', 'って', 'った'),
    ('ぬ', 'な', 'に', 'ね', 'の', 'んで', 'んだ'),
    ('ぶ', 'ば', 'び', 'べ', 'ぼ', 'んで', 'んだ'),
    ('む', 'ま', 'み', 'め', 'も', 'んで', 'んだ'),
    ('る', 'ら', 'り', 'れ', 'ろ', 'って', 'った'),
  ])
    ..._verb(
      u,
      WordClass.godan,
      negativeStem: a,
      masuStem: i,
      conditional: '$eば',
      volitional: '$oう',
      te: te,
      ta: ta,
      // Potential, passive, causative and the short causative-passive.
      ichidanForms: ['$eる', '$aれる', '$aせる', '$aされる'],
      imperatives: [e],
    ),
  // 行く is the one く verb with って.
  for (final stem in const ['い', '行', 'ゆ', '逝', '往']) ...[
    _Rule('$stemって', '$stemく', WordClass.godan, formClass: WordClass.teForm),
    _Rule('$stemった', '$stemく', WordClass.godan, formClass: WordClass.taForm),
  ],
  ..._verb(
    'る',
    WordClass.ichidan,
    negativeStem: '',
    masuStem: '',
    conditional: 'れば',
    volitional: 'よう',
    te: 'て',
    ta: 'た',
    // れる is the everyday potential (食べれる).
    ichidanForms: const ['られる', 'れる', 'させる'],
    imperatives: const ['ろ'],
  ),
  ..._verb(
    'する',
    WordClass.suru,
    negativeStem: 'し',
    zuStem: 'せ',
    masuStem: 'し',
    conditional: 'すれば',
    volitional: 'しよう',
    te: 'して',
    ta: 'した',
    ichidanForms: const ['される', 'させる'],
    imperatives: const ['しろ', 'せよ'],
  ),
  for (final (ku, ki, ko) in const [('来', '来', '来'), ('く', 'き', 'こ')])
    ..._verb(
      '$kuる',
      WordClass.kuru,
      negativeStem: ko,
      masuStem: ki,
      conditional: '$kuれば',
      volitional: '$koよう',
      te: '$kiて',
      ta: '$kiた',
      ichidanForms: ['$koられる', '$koれる', '$koさせる'],
      imperatives: ['$koい'],
    ),
  const _Rule('する', '', WordClass.suruNoun, formClass: WordClass.suru),
  const _Rule('できる', '', WordClass.suruNoun, formClass: WordClass.ichidan),

  // ── Adjectives ───────────────────────────────────────────────────
  ..._adjective('', 'い'),
  // いい conjugates as よい (かっこよかった).
  ..._adjective('よ', 'いい'),
  // The contracted and joining forms of ない, which conjugates as an
  // adjective itself.
  for (final suffix in const ['なきゃ', 'なくちゃ', 'ないで'])
    _Rule(suffix, 'ない', WordClass.iAdjective),
  for (final suffix in const ['な', 'に'])
    _Rule(suffix, '', WordClass.naAdjective, isWeak: true),

  // ── Endings on endings ───────────────────────────────────────────
  for (final suffix in const ['ません', 'ませんでした', 'ました', 'まして', 'ましょう'])
    _Rule(suffix, 'ます', WordClass.masuForm),
  for (final (ta, te, contracted, oku) in const [
    ('た', 'て', 'ちゃう', 'とく'),
    ('だ', 'で', 'じゃう', 'どく'),
  ]) ...[
    for (final suffix in ['$taら', '$taり']) _Rule(suffix, ta, WordClass.taForm),
    for (final (suffix, formClass) in [
      ('$teいる', WordClass.ichidan),
      ('$teる', WordClass.ichidan),
      ('$teみる', WordClass.ichidan),
      ('$teくれる', WordClass.ichidan),
      ('$teあげる', WordClass.ichidan),
      ('$teある', WordClass.godan),
      ('$teいく', WordClass.godan),
      ('$teおく', WordClass.godan),
      (oku, WordClass.godan),
      ('$teしまう', WordClass.godan),
      (contracted, WordClass.godan),
      ('$teもらう', WordClass.godan),
      ('$teくる', WordClass.kuru),
      ('$teほしい', WordClass.iAdjective),
      ('$te欲しい', WordClass.iAdjective),
      ('$teください', null),
      ('$te下さい', null),
      ('$teから', null),
      ('$teも', null),
      ('$teは', null),
    ])
      _Rule(suffix, te, WordClass.teForm, formClass: formClass),
  ],
];

/// The forms of the verbs that end in [ending].
List<_Rule> _verb(
  String ending,
  WordClass verbClass, {
  required String negativeStem,
  String? zuStem,
  required String masuStem,
  required String conditional,
  required String volitional,
  required String te,
  required String ta,
  required List<String> ichidanForms,
  required List<String> imperatives,
}) {
  _Rule rule(String suffix, [WordClass? formClass]) =>
      _Rule(suffix, ending, verbClass, formClass: formClass);
  final zu = '${zuStem ?? negativeStem}ず';
  return [
    rule('$negativeStemない', WordClass.iAdjective),
    rule(zu),
    rule('$zuに'),
    rule('$masuStemます', WordClass.masuForm),
    rule('$masuStemたい', WordClass.iAdjective),
    rule('$masuStemたがる', WordClass.godan),
    rule('$masuStemやすい', WordClass.iAdjective),
    rule('$masuStemにくい', WordClass.iAdjective),
    rule('$masuStemすぎる', WordClass.ichidan),
    rule('$masuStemそう', WordClass.naAdjective),
    rule('$masuStemなさい'),
    rule('$masuStemながら'),
    rule(conditional),
    rule(volitional),
    rule(te, WordClass.teForm),
    rule(ta, WordClass.taForm),
    for (final form in ichidanForms) rule(form, WordClass.ichidan),
    for (final form in [...imperatives, masuStem])
      _Rule(form, ending, verbClass, isWeak: true),
  ];
}

/// The forms of the adjectives that end in [ending].
List<_Rule> _adjective(String stem, String ending) => [
  for (final (suffix, formClass) in const [
    ('くない', WordClass.iAdjective),
    ('く', null),
    ('くて', WordClass.teForm),
    ('くなる', WordClass.godan),
    ('かった', WordClass.taForm),
    ('ければ', null),
    ('さ', null),
    ('そう', WordClass.naAdjective),
    ('すぎる', WordClass.ichidan),
  ])
    _Rule('$stem$suffix', ending, WordClass.iAdjective, formClass: formClass),
];
