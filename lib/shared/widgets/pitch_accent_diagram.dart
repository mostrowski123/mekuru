import 'package:material_ui/material_ui.dart';
import 'package:mekuru/features/dictionary/data/services/dictionary_query_service.dart';
import 'package:mekuru/features/dictionary/data/services/pitch_pattern.dart';
import 'package:mekuru/shared/theme/app_theme.dart';

/// A visual diagram showing the pitch accent pattern for a Japanese word.
///
/// Draws mora text along the baseline with dots above at high/low positions,
/// connected by lines. A red dot marks the downstep position.
class PitchAccentDiagram extends StatelessWidget {
  const PitchAccentDiagram({
    super.key,
    required this.reading,
    required this.downstepPosition,
    this.fontSize = 14.0,
    this.color,
  });

  final String reading;
  final int downstepPosition;
  final double fontSize;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final morae = splitIntoMorae(reading);
    final pattern = pitchPattern(downstepPosition, morae.length);
    if (morae.isEmpty || pattern == null) return const SizedBox.shrink();

    final effectiveColor = color ?? Theme.of(context).colorScheme.onSurface;
    final downstepColor = Theme.of(context).colorScheme.error;
    final widths = [
      for (final mora in morae) _PitchAccentPainter.moraWidth(mora, fontSize),
    ];
    final particleWidth = _PitchAccentPainter.particleWidth(fontSize);

    Widget row(int start, int end, double moraeWidth) {
      final isLast = end == morae.length;
      return CustomPaint(
        painter: _PitchAccentPainter(
          morae: morae.sublist(start, end),
          // The last row also carries the particle's pitch.
          pattern: pattern.sublist(start, isLast ? end + 1 : end),
          downstepIndex: downstepPosition - 1 - start,
          fontSize: fontSize,
          textColor: effectiveColor,
          lineColor: effectiveColor,
          downstepColor: downstepColor,
        ),
        child: SizedBox(
          width: moraeWidth + (isLast ? particleWidth : 0),
          height: PitchDiagramGeometry(fontSize).height,
        ),
      );
    }

    // The painter draws at its natural size whatever box it gets, so a
    // diagram wider than the line is split into rows of morae (at the font
    // size the reader chose) rather than painted past the edge.
    return LayoutBuilder(
      builder: (context, constraints) {
        final rows = <Widget>[];
        var start = 0;
        while (start < morae.length) {
          var end = start + 1;
          var width = widths[start];
          while (end < morae.length &&
              width +
                      PitchDiagramGeometry.moraSpacing +
                      widths[end] +
                      particleWidth <=
                  constraints.maxWidth) {
            width += PitchDiagramGeometry.moraSpacing + widths[end];
            end++;
          }
          rows.add(row(start, end, width));
          start = end;
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: rows,
        );
      },
    );
  }
}

/// One [PitchAccentDiagram] per accent, wrapped side by side.
class PitchAccentDiagrams extends StatelessWidget {
  const PitchAccentDiagrams({
    super.key,
    required this.accents,
    this.fontSize = 14.0,
    this.color,
  });

  final List<PitchAccentResult> accents;
  final double fontSize;
  final Color? color;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 12,
    runSpacing: 4,
    children: [
      for (final p in accents)
        PitchAccentDiagram(
          reading: p.reading,
          downstepPosition: p.downstepPosition,
          fontSize: fontSize,
          color: color,
        ),
    ],
  );
}

/// Paints one row of a diagram: [morae] with their pitch [pattern], which has
/// one more entry than [morae] when the row ends with the particle.
class _PitchAccentPainter extends CustomPainter {
  _PitchAccentPainter({
    required this.morae,
    required this.pattern,
    required this.downstepIndex,
    required this.fontSize,
    required this.textColor,
    required this.lineColor,
    required this.downstepColor,
  });

  final List<String> morae;
  final List<bool> pattern;

  /// Index in [morae] of the mora before the downstep; outside it when the
  /// downstep is in another row or there is none.
  final int downstepIndex;
  final double fontSize;
  final Color textColor;
  final Color lineColor;
  final Color downstepColor;

  static double moraWidth(String mora, double fontSize) =>
      (_createTextPainter(mora, fontSize)..layout()).width;

  /// Room taken by the particle marker after the last mora.
  static double particleWidth(double fontSize) =>
      PitchDiagramGeometry.particleExtraSpacing +
      (_createTextPainter('(', fontSize * 0.8)..layout()).width +
      PitchDiagramGeometry.dotRadius * 2;

  static TextPainter _createTextPainter(
    String text,
    double size, [
    Color color = Colors.black,
  ]) {
    return TextPainter(
      text: TextSpan(
        text: text,
        style: japaneseTextStyle.copyWith(fontSize: size, color: color),
      ),
      textDirection: TextDirection.ltr,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final geometry = PitchDiagramGeometry(fontSize);
    final highY = geometry.highY;
    final lowY = geometry.lowY;

    final linePaint = Paint()
      ..color = lineColor.withValues(alpha: 0.6)
      ..strokeWidth = PitchDiagramGeometry.lineWidth
      ..style = PaintingStyle.stroke;

    final dotPaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.fill;

    final downstepPaint = Paint()
      ..color = downstepColor
      ..style = PaintingStyle.fill;

    // Measure mora widths and compute x centers
    final moraCenters = <double>[];
    double x = 0;

    for (var i = 0; i < morae.length; i++) {
      final tp = _createTextPainter(morae[i], fontSize, textColor);
      tp.layout();
      moraCenters.add(x + tp.width / 2);

      // Draw mora text
      tp.paint(canvas, Offset(x, geometry.textTop));
      x += tp.width + PitchDiagramGeometry.moraSpacing;
    }

    // Draw dots and connecting lines for morae
    for (var i = 0; i < morae.length; i++) {
      final cx = moraCenters[i];
      final cy = pattern[i] ? highY : lowY;

      // Draw connecting line to next mora
      if (i < morae.length - 1) {
        final nextCx = moraCenters[i + 1];
        final nextCy = pattern[i + 1] ? highY : lowY;
        canvas.drawLine(Offset(cx, cy), Offset(nextCx, nextCy), linePaint);
      }

      // Draw dot
      canvas.drawCircle(
        Offset(cx, cy),
        PitchDiagramGeometry.dotRadius,
        i == downstepIndex ? downstepPaint : dotPaint,
      );
    }

    // Draw particle dot (dashed line connection)
    if (morae.isNotEmpty && pattern.length > morae.length) {
      final lastMoraCx = moraCenters.last;
      final lastMoraCy = pattern[morae.length - 1] ? highY : lowY;
      final particleCx = geometry.particleX(
        x - PitchDiagramGeometry.moraSpacing,
      );
      final particleCy = pattern[morae.length] ? highY : lowY;

      // Dashed line to particle
      final dashPaint = Paint()
        ..color = lineColor.withValues(alpha: 0.3)
        ..strokeWidth = PitchDiagramGeometry.lineWidth
        ..style = PaintingStyle.stroke;
      canvas.drawLine(
        Offset(lastMoraCx, lastMoraCy),
        Offset(particleCx, particleCy),
        dashPaint,
      );

      // Particle dot (smaller, more transparent)
      canvas.drawCircle(
        Offset(particleCx, particleCy),
        PitchDiagramGeometry.particleDotRadius,
        Paint()..color = lineColor.withValues(alpha: 0.4),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PitchAccentPainter oldDelegate) {
    return oldDelegate.morae != morae ||
        oldDelegate.pattern != pattern ||
        oldDelegate.downstepIndex != downstepIndex ||
        oldDelegate.fontSize != fontSize ||
        oldDelegate.textColor != textColor ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.downstepColor != downstepColor;
  }
}
