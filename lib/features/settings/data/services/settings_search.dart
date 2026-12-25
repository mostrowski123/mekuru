import 'package:mekuru/core/utils/search_key.dart';
import 'package:mekuru/features/settings/data/models/setting_id.dart';

/// One setting's text in one language, folded for matching.
class SettingSearchEntry {
  SettingSearchEntry(
    this.id, {
    required String title,
    required Iterable<String> more,
    required String path,
  }) : _title = _fold(title),
       _more = more.map(_fold).join('\n'),
       _path = _fold(path);

  final SettingId id;
  final String _title;

  /// What else describes the setting: its subtitle, its choices.
  final String _more;

  /// The pages that lead to it.
  final String _path;

  /// How well [words] match, best first, or null when they don't: each has to
  /// be somewhere in the entry, and one outside [_path]. Otherwise the name
  /// of a page would list every row on it.
  int? _rank(List<String> words) {
    bool named(String word) => _title.contains(word) || _more.contains(word);
    if (!words.any(named)) return null;
    if (!words.every((word) => named(word) || _path.contains(word))) {
      return null;
    }
    if (_title.startsWith(words.join())) return 0;
    return words.every(_title.contains) ? 1 : 2;
  }
}

/// The settings of [entries] that match [query], best first, and in the order
/// of their rows where they match equally well. A setting with several
/// entries (one per language) counts once.
List<SettingId> matchSettings(
  String query,
  Iterable<SettingSearchEntry> entries,
) {
  final words = [
    for (final word in query.split(RegExp(r'\s+')))
      if (_fold(word) case final folded when folded.isNotEmpty) folded,
  ];
  if (words.isEmpty) return const [];
  final ranks = <SettingId, int>{};
  for (final entry in entries) {
    final rank = entry._rank(words);
    if (rank != null && rank < (ranks[entry.id] ?? rank + 1)) {
      ranks[entry.id] = rank;
    }
  }
  return ranks.keys.toList()..sort(
    (a, b) => ranks[a] == ranks[b]
        ? a.index.compareTo(b.index)
        : ranks[a]!.compareTo(ranks[b]!),
  );
}

/// The letters of the app's languages that people type without their mark.
const _plainLetters = {
  'á': 'a',
  'é': 'e',
  'í': 'i',
  'ó': 'o',
  'ú': 'u',
  'ü': 'u',
  'ñ': 'n',
  'ё': 'е',
  'й': 'и',
};
final _markedLetter = RegExp('[${_plainLetters.keys.join()}]');
final _notLetterOrDigit = RegExp(r'[^\p{L}\p{N}]', unicode: true);

/// [searchKey], and also no accents and no punctuation: "tamano" finds
/// "Tamaño", "autobackup" finds "Auto-backup".
String _fold(String text) => searchKey(text)
    .replaceAllMapped(_markedLetter, (m) => _plainLetters[m[0]]!)
    .replaceAll(_notLetterOrDigit, '');
