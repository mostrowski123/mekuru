// ignore_for_file: discarded_futures
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mekuru/l10n/l10n.dart';

import '../../data/services/ocr_background_worker.dart';
import '../providers/local_ocr_providers.dart';
import '../providers/ocr_progress_provider.dart';
import 'local_ocr_widgets.dart';

/// Overlay widget displayed on top of book covers in the library grid
/// to show OCR processing progress.
///
/// Shows a semi-transparent overlay with:
/// - Page count (e.g., "42/200 pages")
/// - Estimated time remaining
/// - Linear progress bar at the bottom
class OcrProgressOverlay extends ConsumerWidget {
  final int bookId;

  const OcrProgressOverlay({super.key, required this.bookId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressAsync = ref.watch(ocrProgressProvider(bookId));
    final local = ref.watch(localOcrJobProvider(bookId));
    // Only live work earns a badge; finished, paused and failed jobs are shown
    // in the reader's OCR sheet. The badge is deliberately not tappable: the
    // tile's own Listener already opens the book, so a tap target here pushed
    // a second (possibly empty) sheet on top of the reader.
    if (local != null &&
        local.isActive &&
        progressAsync.asData?.value?.status != OcrStatus.running) {
      final eta = localOcrEta(context, local);
      const label = TextStyle(color: Colors.white, fontSize: 11);
      return Positioned.fill(
        child: Container(
          color: Colors.black.withValues(alpha: 0.72),
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.document_scanner, color: Colors.white),
              Text(
                context.l10n.localOcrOnDevice,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: label,
              ),
              Text(
                context.l10n.ocrPagesProgress(
                  completed: local.processed,
                  total: local.total,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: label,
              ),
              // Phase and time left share one row: a fifth row of wrapping
              // text overflowed a phone-width cover and clipped the estimate.
              Text(
                local.status != 'running'
                    ? localOcrPhase(context, local)
                    : eta.isEmpty
                    ? context.l10n.localOcrEstimating
                    : eta,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: label,
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: local.fraction),
            ],
          ),
        ),
      );
    }

    return progressAsync.when(
      data: (progress) {
        if (progress == null) return const SizedBox.shrink();
        if (progress.status == OcrStatus.idle) return const SizedBox.shrink();

        // Show "Completed" briefly, then hide
        if (progress.status == OcrStatus.completed) {
          return _CompletedOverlay();
        }

        if (progress.status == OcrStatus.failed) {
          return _FailedOverlay(errorMessage: progress.errorMessage);
        }

        if (progress.status == OcrStatus.cancelled &&
            progress.completed > 0 &&
            progress.completed < progress.total) {
          return _PausedOverlay(
            completed: progress.completed,
            total: progress.total,
          );
        }

        if (progress.status == OcrStatus.running) {
          return _RunningOverlay(progress: progress);
        }

        return const SizedBox.shrink();
      },
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}

class _RunningOverlay extends StatelessWidget {
  final OcrProgress progress;

  const _RunningOverlay({required this.progress});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fraction = progress.total > 0
        ? progress.completed / progress.total
        : 0.0;

    // Calculate ETA
    String etaText = '';
    if (progress.avgSecondsPerPage != null && progress.avgSecondsPerPage! > 0) {
      final remaining = progress.total - progress.completed;
      final etaSeconds = (remaining * progress.avgSecondsPerPage!).round();
      if (etaSeconds < 60) {
        etaText = l10n.ocrEtaSecondsRemaining(seconds: etaSeconds);
      } else if (etaSeconds < 3600) {
        etaText = l10n.ocrEtaMinutesRemaining(
          minutes: (etaSeconds / 60).ceil(),
        );
      } else {
        final hours = etaSeconds ~/ 3600;
        final mins = (etaSeconds % 3600) ~/ 60;
        etaText = l10n.ocrEtaHoursMinutesRemaining(hours: hours, minutes: mins);
      }
    }

    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.7),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.ocrPagesProgress(
                completed: progress.completed,
                total: progress.total,
              ),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (etaText.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                etaText,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 10,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: fraction,
                  backgroundColor: Colors.white24,
                  color: Colors.white,
                  minHeight: 3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PausedOverlay extends StatelessWidget {
  final int completed;
  final int total;

  const _PausedOverlay({required this.completed, required this.total});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.pause_circle_outline,
              color: Colors.white,
              size: 28,
            ),
            const SizedBox(height: 4),
            Text(
              context.l10n.ocrPagesProgress(completed: completed, total: total),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              context.l10n.ocrPaused,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompletedOverlay extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      // Live regions here and on the failed overlay: OCR runs in the
      // background, and this is the only sign that it ended.
      child: Semantics(
        container: true,
        liveRegion: true,
        child: Container(
          // Dark enough that the white label stays readable over a light
          // cover.
          color: Colors.green.shade900.withValues(alpha: 0.85),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, color: Colors.white, size: 32),
              const SizedBox(height: 4),
              Text(
                context.l10n.ocrComplete,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FailedOverlay extends StatelessWidget {
  final String? errorMessage;

  const _FailedOverlay({this.errorMessage});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Semantics(
        container: true,
        liveRegion: true,
        child: GestureDetector(
          onTap: errorMessage != null
              ? () => _showErrorDialog(context, errorMessage!)
              : null,
          child: Container(
            color: Colors.red.shade900.withValues(alpha: 0.85),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.white, size: 28),
                const SizedBox(height: 4),
                Text(
                  context.l10n.ocrFailed,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (errorMessage != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    context.l10n.ocrTapForDetails,
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  static void _showErrorDialog(BuildContext context, String message) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.ocrFailed),
        content: Text(describeOcrFailure(context.l10n, message)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(context.l10n.commonOk),
          ),
        ],
      ),
    );
  }
}
