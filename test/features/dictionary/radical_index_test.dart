import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/features/dictionary/data/services/radical_index.dart';

void main() {
  late RadicalIndex index;

  setUpAll(() {
    index = RadicalIndex.parse(
      File('assets/radicals/radicals.json').readAsStringSync(),
    );
  });

  int part(String display) =>
      index.radicals.indexWhere((r) => r.display == display);
  List<String> kanji(Set<int> picked) => index.select(picked).matches;

  test('with nothing picked there are no matches and every part is open', () {
    final selection = index.select({});
    expect(selection.matches, isEmpty);
    expect(selection.available, hasLength(index.radicals.length));
  });

  test('picking parts narrows to the kanji that contain all of them', () {
    final both = kanji({part('言'), part('口')});
    expect(both, containsAll(['語', '話', '詰', '調']));
    // 読 has 言 but no 口.
    expect(both, isNot(contains('読')));
    expect(kanji({part('言')}), containsAll([...both, '読']));
  });

  test('matches come fewest strokes first, then most frequent first', () {
    final mouth = kanji({part('口')});
    expect(mouth.first, '口');
    // 右 (5 strokes) before 語 (14); 号 and 只 are both 5, 号 the commoner.
    expect(mouth.indexOf('右'), lessThan(mouth.indexOf('語')));
    expect(mouth.indexOf('号'), lessThan(mouth.indexOf('只')));
  });

  test('only parts that still lead to a kanji stay open', () {
    final picked = {part('言'), part('口')};
    final available = index.select(picked).available;
    expect(available, containsAll(picked));
    expect(available, isNot(contains(part('龠'))));
    for (final next in available.difference(picked)) {
      expect(index.select({...picked, next}).matches, isNotEmpty);
    }
  });

  test('parts RADKFILE names by a stand-in kanji show as the part', () {
    for (final shown in ['亻', '氵', '辶']) {
      expect(index.radicals.map((r) => r.display), contains(shown));
    }
    for (final standIn in ['化', '汁', '込']) {
      expect(index.radicals.map((r) => r.display), isNot(contains(standIn)));
    }
  });

  test('the picker rows group every part by stroke count, fewest first', () {
    final strokes = [for (final g in index.strokeGroups) g.strokes];
    expect(strokes, orderedEquals([...strokes]..sort()));
    expect(index.strokeGroups.expand((g) => g.radicals).toList(), [
      for (var i = 0; i < index.radicals.length; i++) i,
    ]);
  });

  test('every JIS X 0208 kanji can be reached', () {
    final reachable = {
      for (var i = 0; i < index.radicals.length; i++)
        ...index.select({i}).matches,
    };
    expect(reachable, hasLength(6355));
  });
}
