import 'package:mekuru/features/reader/data/services/furigana_generator.dart';
import 'package:mekuru/features/reader/data/services/mecab_service.dart';

/// A [FuriganaTokenizer] with canned tokens for each input text; unknown
/// text has none. [ready] false plays MeCab not coming up.
class FakeFuriganaTokenizer implements FuriganaTokenizer {
  FakeFuriganaTokenizer(this._byInput, {this.ready = true});

  final Map<String, List<TokenInfo>> _byInput;
  final bool ready;

  @override
  Future<bool> ensureReady() async => ready;

  @override
  List<TokenInfo> tokenize(String text) =>
      _byInput[text] ?? const <TokenInfo>[];
}

/// A MeCab token: [surface] read as [reading] (katakana) at [start].
TokenInfo fakeToken(String surface, String reading, int start) => TokenInfo(
  surface: surface,
  dictionaryForm: surface,
  reading: reading,
  pos: '',
  startInText: start,
);
