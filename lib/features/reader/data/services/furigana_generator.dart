import 'package:mekuru/core/utils/japanese_text.dart';
import 'package:mekuru/features/reader/data/models/reader_settings.dart';
import 'package:mekuru/features/reader/data/services/mecab_service.dart';
import 'package:mekuru/shared/widgets/furigana_text.dart';

/// What decides which words get furigana: the mode, and the thresholds the
/// filtered modes use.
typedef FuriganaRule = ({
  FuriganaMode mode,
  int jlptLevel,
  Set<int> knownKanji,
});

/// The per-word rule of a filtered mode — true when [word] still needs
/// furigana — or null for modes that annotate everything (or nothing).
/// [FuriganaMode.aboveLevel] keys off the JLPT threshold,
/// [FuriganaMode.wanikani] off the [knownKanji] rune set. Every consumer
/// (generator, authored-ruby policy, webview handler) derives from this one
/// function so the halves of a mode cannot disagree.
bool Function(String word)? furiganaWordFilter(
  FuriganaMode mode,
  int jlptLevel, {
  Set<int> knownKanji = const {},
}) => switch (mode) {
  FuriganaMode.aboveLevel => (word) => wordNeedsFuriganaAboveLevel(
    word,
    jlptLevel,
  ),
  FuriganaMode.wanikani => (word) => wordHasUnknownKanji(word, knownKanji),
  _ => null,
};

/// The real-MeCab generator preconfigured for [mode]: filtered modes skip
/// the tokens [furiganaWordFilter] rejects, every other generating mode
/// annotates everything. Shared by the reader's webview handler and the
/// EPUB exporter.
FuriganaGenerator furiganaGeneratorFor(
  FuriganaMode mode,
  int jlptLevel, {
  Set<int> knownKanji = const {},
}) {
  final needsFurigana = furiganaWordFilter(
    mode,
    jlptLevel,
    knownKanji: knownKanji,
  );
  return FuriganaGenerator(
    const MecabFuriganaTokenizer(),
    skipToken: needsFurigana == null
        ? null
        : (token) => !needsFurigana(token.surface),
  );
}

/// The authored-ruby policy paired with [furiganaGeneratorFor]: filtered
/// modes strip publisher ruby whose base [furiganaWordFilter] rejects, every
/// other mode leaves it alone (null).
bool Function(String baseText)? authoredRubyStripFor(
  FuriganaMode mode,
  int jlptLevel, {
  Set<int> knownKanji = const {},
}) {
  final needsFurigana = furiganaWordFilter(
    mode,
    jlptLevel,
    knownKanji: knownKanji,
  );
  return needsFurigana == null ? null : (base) => !needsFurigana(base);
}

/// Abstraction over MeCab so the generator can be unit-tested with a fake.
abstract class FuriganaTokenizer {
  /// Brings the tokenizer up if needed; `false` when it cannot come up.
  Future<bool> ensureReady();

  List<TokenInfo> tokenize(String text);
}

class MecabFuriganaTokenizer implements FuriganaTokenizer {
  const MecabFuriganaTokenizer();

  @override
  Future<bool> ensureReady() async {
    // Furigana readings only need IPADIC (see [MecabService.init] on the
    // flag).
    final ready = await MecabService.instance.ensureInitialized(
      upgradeToEnhanced: false,
    );
    if (!ready) return false;
    // Wait out any in-flight UniDic-lite upgrade: the JS bridge caches
    // annotations for the whole webview session, so generating mid-swap
    // would pin pre-upgrade readings past the swap.
    await MecabService.instance.settledLayout();
    return true;
  }

  /// Reads [text] with its kanji in their typed forms, the only ones IPADIC
  /// has (嘘, not 噓). The surfaces have them too; the offsets still fit [text].
  @override
  List<TokenInfo> tokenize(String text) =>
      MecabService.instance.tokenizeForFurigana(withTypedKanji(text));
}

/// Generates per-kanji furigana annotations for batches of input strings.
///
/// For each input, the result is a `{source, segments}` map where `segments`
/// is an ordered list of `{t, f?}` entries: `t` is the literal characters and
/// `f` (when present) is the hiragana reading to render above `t` in a `<rt>`.
/// Segments concatenated together reproduce `source` exactly.
class FuriganaGenerator {
  final FuriganaTokenizer _tokenizer;

  /// When set and returning true for a token, that token is emitted as bare
  /// text with no reading — the hook for coverage filters like
  /// "only kanji above the reader's JLPT level".
  final bool Function(TokenInfo token)? skipToken;

  const FuriganaGenerator(this._tokenizer, {this.skipToken});

  /// Returns null when the tokenizer cannot be brought up, so the JS bridge
  /// can tell "tokenizer unavailable" apart from "no readings found" and skip
  /// caching. Without this gate, annotations generated while MeCab was still
  /// initializing (plain text, no readings) would be cached as successes for
  /// the rest of the webview session.
  Future<List<Map<String, Object?>>?> generate(List<String> inputs) async {
    if (!await _tokenizer.ensureReady()) return null;
    return inputs.map(_generateOne).toList(growable: false);
  }

  Map<String, Object?> _generateOne(String input) {
    if (input.isEmpty) {
      return {'source': input, 'segments': const <Map<String, Object?>>[]};
    }

    return {
      'source': input,
      'segments': [
        for (final span in furiganaSpans(
          input,
          _tokenizer.tokenize(input),
          skipToken: skipToken,
        ))
          {'t': span.text, 'f': ?span.furigana},
      ],
    };
  }
}

/// [input] cut into spans that cover it end to end, by its [tokens]: each
/// kanji run with its reading in hiragana, everything else bare. A token
/// [skipToken] holds stays bare. The text is always [input]'s own: a token's
/// surface can have another form of a kanji.
List<FuriganaSegment> furiganaSpans(
  String input,
  List<TokenInfo> tokens, {
  bool Function(TokenInfo token)? skipToken,
}) {
  if (tokens.isEmpty) return [FuriganaSegment(input)];
  final spans = <FuriganaSegment>[];
  var cursor = 0;
  for (final token in tokens) {
    if (token.startInText > cursor) {
      spans.add(FuriganaSegment(input.substring(cursor, token.startInText)));
    }
    final end = token.startInText + token.surface.length;
    final surface = input.substring(token.startInText, end);
    if (token.reading.isEmpty || (skipToken?.call(token) ?? false)) {
      spans.add(FuriganaSegment(surface));
    } else {
      spans.addAll(segmentFurigana(surface, katakanaToHiragana(token.reading)));
    }
    cursor = end;
  }
  if (cursor < input.length) {
    spans.add(FuriganaSegment(input.substring(cursor)));
  }
  return spans;
}
