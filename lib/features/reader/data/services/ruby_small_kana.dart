import 'package:mekuru/core/utils/japanese_text.dart';
import 'package:mekuru/features/reader/data/services/furigana_generator.dart';

/// A book's own ruby inside a block's text, with rt and rp left out of the
/// text: the base spans [start, end) and [rt] is the furigana the book wrote.
typedef RubyRun = ({int start, int end, String rt});

typedef _Reading = ({int start, int end, String reading});

/// The small kana a fix writes, as MeCab's hiragana reading has them:
/// っ ゃ ゅ ょ. The reader sends only blocks with their full-size forms
/// (`_largeKanaRegex` in reader_bridge.js); keep the two in step.
const _shrinks = {0x3063, 0x3083, 0x3085, 0x3087};

/// [smallKanaRubyFix] for each block the reader sends: `{text, runs}` with
/// runs as `{start, end, rt}`. One list of fixes per block, or null when
/// [tokenizer] cannot start, so the reader can ask again later.
Future<List<List<String?>>?> smallKanaRubyFixBlocks(
  FuriganaTokenizer tokenizer,
  List<Object?> blocks,
) async {
  if (!await tokenizer.ensureReady()) return null;
  return [
    for (final block in blocks.cast<Map<Object?, Object?>>())
      smallKanaRubyFix(tokenizer, block['text']! as String, [
        for (final run
            in (block['runs']! as List).cast<Map<Object?, Object?>>())
          (
            start: (run['start']! as num).toInt(),
            end: (run['end']! as num).toInt(),
            rt: run['rt']! as String,
          ),
      ]),
  ];
}

/// For books that write furigana in full-size kana, an older printing style
/// (合宿 as がつしゆく): each run's furigana with the kana that should be
/// small made small, or null where it stays as the book wrote it.
///
/// A run changes only where MeCab's reading of its base, read in the
/// context of [text], equals its furigana once small kana are made full
/// size. Then only っ ゃ ゅ ょ that MeCab has small change, in the furigana's
/// own script. Adjacent runs (ruby kanji by kanji) are read together, and each
/// on its own when that fails. [tokenizer] must be ready.
List<String?> smallKanaRubyFix(
  FuriganaTokenizer tokenizer,
  String text,
  List<RubyRun> runs,
) {
  final readings = <_Reading>[];
  var at = 0;
  for (final span in furiganaSpans(text, tokenizer.tokenize(text))) {
    final end = at + span.text.length;
    readings.add((
      start: at,
      end: end,
      reading: katakanaToHiragana(span.furigana ?? span.text),
    ));
    at = end;
  }
  final readingAt = {
    for (final (i, reading) in readings.indexed) reading.start: i,
  };

  List<String?>? fix(List<RubyRun> group) =>
      _fix(readings, readingAt[group.first.start], group);

  final fixed = List<String?>.filled(runs.length, null);
  var first = 0;
  while (first < runs.length) {
    var end = first + 1;
    while (end < runs.length && runs[end].start == runs[end - 1].end) {
      end++;
    }
    final together = fix(runs.sublist(first, end));
    if (together != null) {
      fixed.setRange(first, end, together);
    } else if (end - first > 1) {
      for (var i = first; i < end; i++) {
        fixed[i] = fix([runs[i]])?.single;
      }
    }
    first = end;
  }
  return fixed;
}

/// The furigana of [group] fixed, one entry per run (null when unchanged),
/// or null when the group's edges are not reading edges or its furigana is
/// not MeCab's reading. [first] is the reading that starts where the group
/// does, if one does.
List<String?>? _fix(List<_Reading> readings, int? first, List<RubyRun> group) {
  if (first == null) return null;
  final mecab = StringBuffer();
  var next = first;
  while (next < readings.length && readings[next].end <= group.last.end) {
    mecab.write(readings[next].reading);
    next++;
  }
  if (next == first || readings[next - 1].end != group.last.end) return null;

  final want = mecab.toString().runes.toList();
  final book = group.map((run) => run.rt).join().runes.toList();
  if (want.length != book.length) return null;
  final out = <int>[];
  for (var i = 0; i < book.length; i++) {
    if (largeKanaFor(katakanaRuneToHiragana(book[i])) !=
        largeKanaFor(want[i])) {
      return null;
    }
    out.add(
      _shrinks.contains(want[i]) ? smallKanaFor(book[i]) ?? book[i] : book[i],
    );
  }

  final fixed = <String?>[];
  var at = 0;
  for (final run in group) {
    final end = at + run.rt.runes.length;
    final rt = String.fromCharCodes(out.sublist(at, end));
    fixed.add(rt == run.rt ? null : rt);
    at = end;
  }
  return fixed;
}
