/// Picks the dictionary words out of a sentence typed or pasted into the
/// dictionary search. Flutter-free so it stays unit-testable.
library;

import 'dart:math' as math;

import 'package:mekuru/core/utils/japanese_text.dart';
import 'package:mekuru/features/dictionary/data/services/typed_search.dart';
import 'package:mekuru/features/reader/data/services/deinflection.dart';
import 'package:mekuru/features/reader/data/services/mecab_service.dart'
    show TokenInfo, maxTokensPerWord;

/// Splits a sentence into MeCab's tokens. Empty when MeCab is not available.
typedef SentenceTokenizer = List<TokenInfo> Function(String sentence);

/// The words of one sentence: the longest dictionary word from each token on,
/// so 気になる stays whole, without the particles and verb endings between
/// them.
class SentenceWords {
  SentenceWords(List<TokenInfo> tokens) {
    for (var start = 0; start < tokens.length; start++) {
      _spans.add([
        for (
          var end = math.min(start + maxTokensPerWord, tokens.length);
          end > start;
          end--
        )
          ?_Span.of(tokens.sublist(start, end)),
      ]);
    }
  }

  /// Per token, the spans that start with it, longest first.
  final _spans = <List<_Span>>[];

  /// The spellings and readings to look up for [pick].
  Set<String> get terms => {
    for (final spans in _spans)
      for (final span in spans) ...span.forms,
  };

  /// The words of the sentence in order, each once. [found] are the words
  /// spelled or read as one of [terms]; [rankOf] is how common one is, lowest
  /// first.
  List<WordKey> pick(Set<WordKey> found, int Function(WordKey) rankOf) {
    final byTerm = <String, List<WordKey>>{};
    for (final word in found) {
      for (final term in {word.$1, word.$2}) {
        (byTerm[term] ??= []).add(word);
      }
    }

    final picked = <WordKey>{};
    var next = 0;
    while (next < _spans.length) {
      var used = 1;
      for (final span in _spans[next]) {
        final word = span.bestOf(byTerm, rankOf);
        if (word == null) continue;
        picked.add(word);
        used = span.tokenCount;
        break;
      }
      next += used;
    }
    return picked.toList();
  }
}

/// Neighbouring tokens that may be one word.
class _Span {
  const _Span._({
    required this.forms,
    required this.reading,
    required this.tokenCount,
    required this.endsInParticle,
  });

  /// Null for what is not worth a card: punctuation, a verb ending, a short
  /// particle, and tokens with something between them.
  static _Span? of(List<TokenInfo> tokens) {
    final first = tokens.first;
    if (_neverStartsWord.contains(first.pos) ||
        !_letter.hasMatch(first.surface)) {
      return null;
    }
    for (var i = 0; i + 1 < tokens.length; i++) {
      final end = tokens[i].startInText + tokens[i].surface.length;
      if (tokens[i + 1].startInText != end) return null;
    }
    final surface = tokens.map((token) => token.surface).join();
    if (first.pos == _particle && surface.length < _longParticle) return null;

    final isOneToken = tokens.length == 1;
    final endsInParticle = !isOneToken && tokens.last.pos == _particle;
    final deinflected = isOneToken || endsInParticle
        ? const <String>[]
        : deinflect(surface);
    return _Span._(
      forms: {
        // Of the words an ending may come from, MeCab knows the one that fits:
        // 遊んだ is 遊ぶ, not 遊む.
        if (tokens.skip(1).every((token) => token.pos == _verbEnding) ||
            deinflected.contains(first.dictionaryForm))
          first.dictionaryForm,
        surface,
        // How Japanese dictionaries write Latin letters and digits.
        toFullWidthLatin(surface),
        ...deinflected,
      },
      reading: katakanaToHiragana(tokens.map((token) => token.reading).join()),
      tokenCount: tokens.length,
      endsInParticle: endsInParticle,
    );
  }

  static const _particle = '助詞';
  static const _verbEnding = '助動詞';
  static const _neverStartsWord = {_verbEnding, 'フィラー'};
  static final _letter = RegExp(r'[\p{L}\p{N}]', unicode: true);

  /// Particles from this length on mean something to look up (について,
  /// けれども).
  static const _longParticle = 4;

  /// What the word may be listed as, likeliest first.
  final Set<String> forms;
  final String reading;
  final int tokenCount;
  final bool endsInParticle;

  /// The word this is among the words [byTerm] lists for each spelling and
  /// reading, or null.
  WordKey? bestOf(
    Map<String, List<WordKey>> byTerm,
    int Function(WordKey) rankOf,
  ) {
    WordKey? best(List<WordKey> candidates) {
      final readAsHere = [
        for (final word in candidates)
          if (katakanaToHiragana(word.$2.isEmpty ? word.$1 : word.$2) ==
              reading)
            word,
      ];
      // 今日は is a greeting only when it is read こんにちは.
      final fitting = readAsHere.isNotEmpty || endsInParticle
          ? readAsHere
          : candidates;
      if (fitting.isEmpty) return null;
      return fitting.reduce((a, b) => rankOf(b) < rankOf(a) ? b : a);
    }

    for (final form in forms) {
      final spelled = best([
        for (final word in byTerm[form] ?? const <WordKey>[])
          if (word.$1 == form) word,
      ]);
      if (spelled != null) return spelled;
    }
    for (final form in forms) {
      if (form.length < 2) continue;
      final sounding = best([
        for (final word in byTerm[form] ?? const <WordKey>[])
          // Several tokens that merely sound like a word are one by accident
          // (持っていこう, 抵抗), unless it is a phrase as well (ことがある,
          // 事がある).
          if (tokenCount == 1 || word.$1.runes.any(isKana)) word,
      ]);
      if (sounding != null) return sounding;
    }
    return null;
  }
}
