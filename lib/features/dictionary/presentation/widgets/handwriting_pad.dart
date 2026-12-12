// ignore_for_file: discarded_futures
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/features/dictionary/data/services/handwriting/handwriting_recognizer.dart';
import 'package:mekuru/features/dictionary/presentation/providers/handwriting_providers.dart';
import 'package:mekuru/features/dictionary/presentation/widgets/handwriting_model_tile.dart';
import 'package:mekuru/features/dictionary/presentation/widgets/kanji_strip.dart';
import 'package:mekuru/l10n/l10n.dart';
import 'package:mekuru/shared/widgets/scroll_end_inset.dart';

/// Draw a kanji with a finger, then tap it among the candidates. Offers the
/// recognition model's download until it is on the device.
class HandwritingPad extends ConsumerStatefulWidget {
  const HandwritingPad({
    super.key,
    required this.onPicked,
    required this.onDone,
    this.scrollController,
  });

  /// A kanji was tapped. The pad clears for the next one.
  final ValueChanged<String> onPicked;

  /// The Done button: closes the pad.
  final VoidCallback onDone;

  final ScrollController? scrollController;

  @visibleForTesting
  static const drawingAreaKey = ValueKey('handwriting-drawing-area');

  @override
  ConsumerState<HandwritingPad> createState() => _HandwritingPadState();
}

class _HandwritingPadState extends ConsumerState<HandwritingPad> {
  static const _maxSide = 320.0;

  final _drawing = _Drawing();
  final _clock = Stopwatch()..start();

  /// The finger drawing the current stroke; a second finger is ignored.
  int? _pointer;
  List<String> _candidates = const [];

  /// Bumped when a stroke starts or goes, so an answer for an older drawing
  /// is dropped.
  var _version = 0;

  @override
  void initState() {
    super.initState();
    // Download and delete keep the state up to date once it says installed.
    if (!ref.read(handwritingModelStateProvider).isInstalled) {
      ref.read(handwritingModelStateProvider.notifier).checkStatus();
    }
  }

  @override
  void dispose() {
    _drawing.dispose();
    super.dispose();
  }

  InkPoint _point(PointerEvent event) => (
    x: event.localPosition.dx,
    y: event.localPosition.dy,
    t: _clock.elapsedMilliseconds,
  );

  void _down(PointerDownEvent event) {
    if (_pointer != null) return;
    _pointer = event.pointer;
    setState(() {
      _version++;
      _drawing.start(_point(event));
    });
  }

  /// Repaints the drawing alone, not the pad.
  void _move(PointerMoveEvent event) {
    if (event.pointer != _pointer) return;
    _drawing.extend(_point(event));
  }

  void _up(PointerEvent event, double side) {
    if (event.pointer != _pointer) return;
    _pointer = null;
    _recognize(side);
  }

  Future<void> _recognize(double side) async {
    final version = _version;
    // Finished strokes never change: a new list of them is enough.
    final strokes = List.of(_drawing.strokes);
    try {
      final found = await ref
          .read(handwritingRecognizerProvider)
          .recognize(strokes, width: side, height: side);
      if (mounted && version == _version) {
        setState(() => _candidates = found);
      }
    } catch (error) {
      logFailure('dictionary.handwriting_failed', error);
    }
  }

  void _undo(double side) {
    setState(() {
      _version++;
      _drawing.undo();
    });
    if (_drawing.strokes.isEmpty) {
      _clear();
    } else {
      _recognize(side);
    }
  }

  void _clear() => setState(() {
    _version++;
    _drawing.clear();
    _candidates = const [];
    _pointer = null;
  });

  void _pick(String kanji) {
    widget.onPicked(kanji);
    _clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final installed = ref.watch(
      handwritingModelStateProvider.select((state) => state.isInstalled),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.min(constraints.maxWidth - 32, _maxSide);
        final drawn = _drawing.strokes.isNotEmpty;
        return SingleChildScrollView(
          controller: widget.scrollController,
          padding: EdgeInsets.only(bottom: scrollEndInset(context)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KanjiInputHeader(
                title: l10n.handwritingHint,
                actions: [
                  IconButton(
                    tooltip: l10n.handwritingUndoStroke,
                    icon: const Icon(Icons.undo),
                    onPressed: drawn ? () => _undo(side) : null,
                  ),
                  TextButton(
                    onPressed: drawn ? _clear : null,
                    child: Text(l10n.commonClear),
                  ),
                ],
                onDone: widget.onDone,
              ),
              if (installed) ...[
                KanjiStrip(kanji: _candidates, onPicked: _pick),
                Center(child: _drawingArea(side)),
                const SizedBox(height: 16),
              ] else
                const HandwritingModelTile(),
            ],
          ),
        );
      },
    );
  }

  Widget _drawingArea(double side) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: context.l10n.handwritingHint,
      child: RawGestureDetector(
        // Claims every touch on the pad, so drawing never drags the sheet.
        gestures: {
          EagerGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
                EagerGestureRecognizer.new,
                (_) {},
              ),
        },
        child: Listener(
          onPointerDown: _down,
          onPointerMove: _move,
          onPointerUp: (event) => _up(event, side),
          onPointerCancel: (event) => _up(event, side),
          child: RepaintBoundary(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CustomPaint(
                key: HandwritingPad.drawingAreaKey,
                size: Size.square(side),
                painter: _InkPainter(
                  drawing: _drawing,
                  pen: scheme.onSurface,
                  paper: scheme.surfaceContainerHighest,
                  guide: scheme.outlineVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The strokes drawn so far. Tells its painter about each point added, so
/// drawing repaints the pad's canvas without rebuilding the pad.
class _Drawing extends ChangeNotifier {
  final List<InkStroke> strokes = [];

  void start(InkPoint point) {
    strokes.add([point]);
    notifyListeners();
  }

  void extend(InkPoint point) {
    strokes.last.add(point);
    notifyListeners();
  }

  void undo() {
    strokes.removeLast();
    notifyListeners();
  }

  void clear() {
    strokes.clear();
    notifyListeners();
  }
}

class _InkPainter extends CustomPainter {
  _InkPainter({
    required this.drawing,
    required this.pen,
    required this.paper,
    required this.guide,
  }) : super(repaint: drawing);

  final _Drawing drawing;
  final Color pen;
  final Color paper;
  final Color guide;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = paper);
    final guides = Paint()
      ..color = guide
      ..strokeWidth = 1;
    // A cross through the middle, as on kanji practice paper.
    for (var i = 0.0; i < size.width; i += 10) {
      canvas.drawLine(
        Offset(i, size.height / 2),
        Offset(i + 5, size.height / 2),
        guides,
      );
      canvas.drawLine(
        Offset(size.width / 2, i),
        Offset(size.width / 2, i + 5),
        guides,
      );
    }
    final ink = Paint()
      ..color = pen
      ..strokeWidth = size.width / 40
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final stroke in drawing.strokes) {
      final path = Path()..moveTo(stroke.first.x, stroke.first.y);
      for (final p in stroke.skip(1)) {
        path.lineTo(p.x, p.y);
      }
      if (stroke.length == 1) {
        path.lineTo(stroke.first.x + 0.1, stroke.first.y);
      }
      canvas.drawPath(path, ink);
    }
  }

  @override
  bool shouldRepaint(_InkPainter old) =>
      old.drawing != drawing ||
      old.pen != pen ||
      old.paper != paper ||
      old.guide != guide;
}
