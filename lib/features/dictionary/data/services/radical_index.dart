import 'dart:convert';
import 'dart:typed_data';

/// The glyph on the button that opens a radical picker: 部, as in 部首
/// (radical). Kept out of presentation files, which hold no Japanese script.
const radicalButtonGlyph = '部';

/// A component of the radical picker, as RADKFILE lists it.
class Radical {
  const Radical({required this.display, required this.strokes});

  /// The glyph the picker shows. RADKFILE names a component with no code
  /// point of its own by a kanji that contains it (化 for 亻); the build
  /// script maps those back.
  final String display;

  final int strokes;
}

/// What the picker shows for a set of picked components.
class RadicalSelection {
  const RadicalSelection({required this.matches, required this.available});

  /// Kanji containing every picked component, fewest strokes first and most
  /// frequent first within a stroke count. Empty while nothing is picked.
  final List<String> matches;

  /// Indexes into [RadicalIndex.radicals] that still lead to a match when
  /// added, plus the picked ones (so they can be unpicked).
  final Set<int> available;
}

/// Multi-radical lookup over RADKFILE: which kanji contain all of a set of
/// components. Built from `assets/radicals/radicals.json`
/// (`tools/build_radical_data.py`), whose kanji are already in result order.
class RadicalIndex {
  RadicalIndex._(this.radicals, this.strokeGroups, this._kanji, this._members);

  /// Parses the asset's JSON.
  factory RadicalIndex.parse(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    final kanji = json['kanji'] as String;
    final words = (kanji.length + 31) >> 5;
    final radicals = <Radical>[];
    final members = <Uint32List>[];
    final groups = <int, List<int>>{};
    for (final entry
        in (json['radicals'] as List).cast<Map<String, dynamic>>()) {
      final strokes = entry['strokes'] as int;
      (groups[strokes] ??= []).add(radicals.length);
      radicals.add(
        Radical(display: entry['display'] as String, strokes: strokes),
      );
      final bits = Uint32List(words);
      for (final i in (entry['kanji'] as List).cast<int>()) {
        bits[i >> 5] |= 1 << (i & 31);
      }
      members.add(bits);
    }
    return RadicalIndex._(
      List.unmodifiable(radicals),
      [
        for (final MapEntry(key: strokes, value: indexes) in groups.entries)
          (strokes: strokes, radicals: indexes),
      ],
      kanji,
      members,
    );
  }

  /// Every component, fewest strokes first.
  final List<Radical> radicals;

  /// [radicals]' indexes by stroke count, fewest first: the picker's rows.
  final List<({int strokes, List<int> radicals})> strokeGroups;

  /// Kanji in result order, one UTF-16 unit each (all in the Basic
  /// Multilingual Plane, which the build script checks); a bit in [_members]
  /// is an index here. One string: a list of 6,355 would take ten times the
  /// memory.
  final String _kanji;

  /// One bit set over [_kanji] per component.
  final List<Uint32List> _members;

  RadicalSelection select(Set<int> picked) {
    if (picked.isEmpty) {
      return RadicalSelection(
        matches: const [],
        available: {for (var i = 0; i < radicals.length; i++) i},
      );
    }
    final hits = Uint32List.fromList(_members[picked.first]);
    for (final r in picked.skip(1)) {
      final bits = _members[r];
      for (var w = 0; w < hits.length; w++) {
        hits[w] &= bits[w];
      }
    }

    final matches = <String>[];
    for (var w = 0; w < hits.length; w++) {
      var word = hits[w];
      while (word != 0) {
        final bit = word & -word;
        matches.add(_kanji[(w << 5) + bit.bitLength - 1]);
        word &= word - 1;
      }
    }

    final available = {...picked};
    for (var r = 0; r < radicals.length; r++) {
      if (available.contains(r)) continue;
      final bits = _members[r];
      for (var w = 0; w < hits.length; w++) {
        if (hits[w] & bits[w] != 0) {
          available.add(r);
          break;
        }
      }
    }
    return RadicalSelection(matches: matches, available: available);
  }
}
