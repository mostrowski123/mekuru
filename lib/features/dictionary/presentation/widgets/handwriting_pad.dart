// ignore_for_file: discarded_futures
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/features/dictionary/data/services/handwriting/kanji_recognizer.dart';
import 'package:mekuru/features/dictionary/data/services/handwriting/ml_kit_handwriting.dart'
    show handwritingModelSize;
import 'package:mekuru/features/dictionary/presentation/providers/handwriting_providers.dart';
import 'package:mekuru/features/dictionary/presentation/widgets/kanji_strip.dart';
import 'package:mekuru/l10n/l10n.dart';
import 'package:mekuru/shared/downloads/download_tile_state.dart';
import 'package:mekuru/shared/widgets/download_status.dart';
import 'package:mekuru/shared/widgets/mobile_data_dialog.dart';

/// Opens a draw pad.
class HandwritingPadButton extends StatelessWidget {
  const HandwritingPadButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: context.l10n.dictionarySearchByHandwriting,
    icon: const Icon(Icons.draw_outlined),
    onPressed: onPressed,
  );
}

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

  final _strokes = <InkStroke>[];
  final _clock = Stopwatch()..start();

  /// The finger drawing the current stroke; a second finger is ignored.
  int? _pointer;
  List<String> _candidates = const [];

  /// Bumped on every change to the drawing: repaints it, and drops an answer
  /// for an older drawing.
  var _version = 0;

  @override
  void initState() {
    super.initState();
    ref.read(handwritingModelStateProvider.notifier).checkStatus();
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
      _strokes.add([_point(event)]);
    });
  }

  void _move(PointerMoveEvent event) {
    if (event.pointer != _pointer) return;
    setState(() {
      _version++;
      _strokes.last.add(_point(event));
    });
  }

  void _up(PointerEvent event, double side) {
    if (event.pointer != _pointer) return;
    _pointer = null;
    _recognize(side);
  }

  Future<void> _recognize(double side) async {
    final version = _version;
    final strokes = [for (final s in _strokes) List.of(s)];
    try {
      final found = await ref
          .read(kanjiRecognizerProvider)
          .recognize(strokes, width: side, height: side);
      if (mounted && version == _version) {
        setState(() => _candidates = found);
      }
    } catch (error) {
      logFailure('dictionary.handwriting_failed', error);
    }
  }

  void _undo(double side) {
    if (_strokes.isEmpty) return;
    setState(() {
      _version++;
      _strokes.removeLast();
    });
    if (_strokes.isEmpty) {
      _clear();
    } else {
      _recognize(side);
    }
  }

  void _clear() => setState(() {
    _version++;
    _strokes.clear();
    _candidates = const [];
    _pointer = null;
  });

  void _pick(String kanji) {
    widget.onPicked(kanji);
    _clear();
  }

  @override
  Widget build(BuildContext context) {
    final model = ref.watch(handwritingModelStateProvider);
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.min(constraints.maxWidth - 32, _maxSide);
        return SingleChildScrollView(
          controller: widget.scrollController,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(
                canUndo: _strokes.isNotEmpty,
                onUndo: () => _undo(side),
                onClear: _clear,
                onDone: widget.onDone,
              ),
              if (model.isInstalled) ...[
                KanjiStrip(kanji: _candidates, onPicked: _pick),
                Center(child: _drawingArea(side)),
                const SizedBox(height: 16),
              ] else
                _DownloadPrompt(state: model),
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
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CustomPaint(
              key: HandwritingPad.drawingAreaKey,
              size: Size.square(side),
              painter: _InkPainter(
                strokes: _strokes,
                version: _version,
                ink: scheme.onSurface,
                paper: scheme.surfaceContainerHighest,
                guide: scheme.outlineVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.canUndo,
    required this.onUndo,
    required this.onClear,
    required this.onDone,
  });

  final bool canUndo;
  final VoidCallback onUndo;
  final VoidCallback onClear;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        spacing: 8,
        children: [
          Text(
            l10n.handwritingHint,
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Wrap(
            spacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              IconButton(
                tooltip: l10n.handwritingUndoStroke,
                icon: const Icon(Icons.undo),
                onPressed: canUndo ? onUndo : null,
              ),
              TextButton(
                onPressed: canUndo ? onClear : null,
                child: Text(l10n.commonClear),
              ),
              TextButton(onPressed: onDone, child: Text(l10n.commonDone)),
            ],
          ),
        ],
      ),
    );
  }
}

class _DownloadPrompt extends ConsumerWidget {
  const _DownloadPrompt({required this.state});

  final DownloadTileState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.handwritingNeedsDownload(size: handwritingModelSize)),
          const SizedBox(height: 12),
          if (state.isDownloading)
            const LinearProgressIndicator()
          else
            FilledButton.tonal(
              onPressed: () => askThenDownload(
                context,
                handwritingModelSize,
                ref.read(handwritingModelStateProvider.notifier).download,
                body: (size) => l10n.handwritingMobileDataBody(size: size),
              ),
              child: Text(l10n.commonDownload),
            ),
          if (state.outcome case final outcome?)
            DownloadOutcomeText(outcome, kind: null),
        ],
      ),
    );
  }
}

class _InkPainter extends CustomPainter {
  _InkPainter({
    required this.strokes,
    required this.version,
    required this.ink,
    required this.paper,
    required this.guide,
  });

  final List<InkStroke> strokes;

  /// Changes with every point added or stroke removed.
  final int version;
  final Color ink;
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
    final pen = Paint()
      ..color = ink
      ..strokeWidth = size.width / 40
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final stroke in strokes) {
      final path = Path()..moveTo(stroke.first.x, stroke.first.y);
      for (final p in stroke.skip(1)) {
        path.lineTo(p.x, p.y);
      }
      if (stroke.length == 1) {
        path.lineTo(stroke.first.x + 0.1, stroke.first.y);
      }
      canvas.drawPath(path, pen);
    }
  }

  @override
  bool shouldRepaint(_InkPainter old) =>
      old.version != version ||
      old.ink != ink ||
      old.paper != paper ||
      old.guide != guide;
}
