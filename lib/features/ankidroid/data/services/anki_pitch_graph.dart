import 'dart:convert';

import 'package:mekuru/features/dictionary/data/services/dictionary_query_service.dart';
import 'package:mekuru/features/dictionary/data/services/pitch_pattern.dart';

/// Fill of the dot on the mora before the downstep.
const downstepColor = '#e53935';

/// The in-app diagram's geometry at a 20 px font. Kana are drawn one em wide
/// (no text measuring in an svg); the svg's height is set in em so the graph
/// scales with the card's font.
const _font = 20.0;
const _geometry = PitchDiagramGeometry(_font);

/// The kana's baseline: the top of the kana plus a CJK font's ascent.
final _textBaseline = _geometry.textTop + _font * 0.88;

const _escape = HtmlEscape(HtmlEscapeMode.element);

/// Anki field HTML for [accents]: one inline svg pitch graph per pattern, in
/// the given order, separated by spaces. A pattern whose downstep its reading
/// cannot have is left out.
String pitchGraphHtml(List<PitchAccentResult> accents) =>
    [for (final accent in accents) ?_graph(accent)].join(' ');

String? _graph(PitchAccentResult accent) {
  final morae = splitIntoMorae(accent.reading);
  final pattern = pitchPattern(accent.downstepPosition, morae.length);
  if (morae.isEmpty || pattern == null) return null;

  final centers = <double>[];
  var x = 0.0;
  for (final mora in morae) {
    final width = mora.runes.length * _font;
    centers.add(x + width / 2);
    x += width + PitchDiagramGeometry.moraSpacing;
  }
  final particleX = _geometry.particleX(x - PitchDiagramGeometry.moraSpacing);
  String y(int i) => _n(pattern[i] ? _geometry.highY : _geometry.lowY);
  final downstep = accent.downstepPosition - 1;
  final last = morae.length - 1;

  final out = StringBuffer(
    '<svg xmlns="http://www.w3.org/2000/svg" '
    'viewBox="0 0 ${_n(particleX + PitchDiagramGeometry.dotRadius)} '
    '${_n(_geometry.height)}" '
    'style="height:${_n(_geometry.height / _font)}em;vertical-align:middle">'
    '<g fill="none" stroke="currentColor" '
    'stroke-width="${_n(PitchDiagramGeometry.lineWidth)}">'
    '<polyline stroke-opacity="0.6" points="'
    '${[for (var i = 0; i <= last; i++) '${_n(centers[i])},${y(i)}'].join(' ')}'
    '"/>'
    '<line stroke-opacity="0.3" x1="${_n(centers[last])}" y1="${y(last)}" '
    'x2="${_n(particleX)}" y2="${y(last + 1)}"/></g>'
    '<g fill="currentColor">',
  );
  for (var i = 0; i <= last; i++) {
    final fill = i == downstep ? ' fill="$downstepColor"' : '';
    out.write(
      '<circle cx="${_n(centers[i])}" cy="${y(i)}" '
      'r="${_n(PitchDiagramGeometry.dotRadius)}"$fill/>',
    );
  }
  out.write(
    '<circle cx="${_n(particleX)}" cy="${y(last + 1)}" '
    'r="${_n(PitchDiagramGeometry.particleDotRadius)}" fill-opacity="0.4"/>'
    '</g><g fill="currentColor" font-size="${_n(_font)}" '
    'text-anchor="middle">',
  );
  for (var i = 0; i <= last; i++) {
    out.write(
      '<text x="${_n(centers[i])}" y="${_n(_textBaseline)}">'
      '${_escape.convert(morae[i])}</text>',
    );
  }
  out.write('</g></svg>');
  return out.toString();
}

/// [value] with at most one decimal and no trailing `.0`.
String _n(double value) {
  final s = value.toStringAsFixed(1);
  return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
}
