import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/features/ankidroid/data/services/anki_pitch_graph.dart';
import 'package:mekuru/features/dictionary/data/services/dictionary_query_service.dart';

PitchAccentResult _pitch(String reading, int position) => PitchAccentResult(
  reading: reading,
  downstepPosition: position,
  dictionaryName: 'Pitch',
  dictionaryId: 1,
);

/// The `<circle>` elements of [svg], in document order.
List<Map<String, String>> _circles(String svg) => [
  for (final m in RegExp(r'<circle ([^>]*)/>').allMatches(svg))
    {
      for (final a in RegExp(r'([\w-]+)="([^"]*)"').allMatches(m[1]!))
        a[1]!: a[2]!,
    },
];

List<String> _texts(String svg) => [
  for (final m in RegExp(r'<text[^>]*>([^<]*)</text>').allMatches(svg)) m[1]!,
];

int _svgCount(String html) => RegExp('<svg').allMatches(html).length;

void main() {
  test('no pitch accents give an empty field', () {
    expect(pitchGraphHtml(const []), '');
  });

  test('one pattern is one inline svg sized to the card font', () {
    final html = pitchGraphHtml([_pitch('たべる', 2)]);

    expect(_svgCount(html), 1);
    expect(html, startsWith('<svg'));
    expect(html, contains('viewBox="0 0 83 46"'));
    expect(html, contains('height:2.3em'));
    expect(html, contains('currentColor'));
  });

  test('dots sit high or low by mora and the particle dot is smaller', () {
    final circles = _circles(pitchGraphHtml([_pitch('たべる', 2)]));

    expect(
      [for (final c in circles) (c['cx'], c['cy'])],
      [('10', '17'), ('34', '5'), ('58', '17'), ('80', '17')],
    );
    expect(circles.last['r'], '2.1');
  });

  test('the mora before the downstep is drawn in red', () {
    final circles = _circles(pitchGraphHtml([_pitch('たべる', 2)]));

    expect(
      [for (final c in circles) c['fill']],
      [null, downstepColor, null, null],
    );
  });

  test('a flat word has no red dot', () {
    final html = pitchGraphHtml([_pitch('さかな', 0)]);

    expect(html, isNot(contains(downstepColor)));
  });

  test('each mora is written under its dot, small kana joined', () {
    expect(_texts(pitchGraphHtml([_pitch('きょう', 1)])), ['きょ', 'う']);
  });

  test('several patterns become several graphs, in the given order', () {
    final html = pitchGraphHtml([_pitch('にほん', 2), _pitch('にっぽん', 3)]);

    expect(_svgCount(html), 2);
    expect(html, contains('</svg> <svg'));
    expect(html.indexOf('>ほ<'), lessThan(html.indexOf('>っ<')));
  });

  test('a downstep the reading cannot have is left out', () {
    expect(pitchGraphHtml([_pitch('たべる', 9)]), '');
    expect(_svgCount(pitchGraphHtml([_pitch('たべる', 9), _pitch('たべる', 2)])), 1);
  });

  test('text from the dictionary is escaped', () {
    final html = pitchGraphHtml([_pitch('a<b', 0)]);

    expect(html, contains('&lt;'));
    expect(html, isNot(contains('>a<b')));
  });
}
