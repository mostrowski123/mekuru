import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/features/dictionary/data/services/handwriting/handwriting_recognizer.dart';
import 'package:mekuru/features/dictionary/presentation/providers/handwriting_providers.dart';
import 'package:mekuru/l10n/l10n.dart';
import 'package:mekuru/shared/widgets/download_status.dart';
import 'package:mekuru/shared/widgets/download_tile.dart';
import 'package:mekuru/shared/widgets/mobile_data_dialog.dart';

/// The handwriting model's download row, its outcome and its credit: on the
/// Downloads screen, and on the draw pad until the model is on the device.
/// ML Kit's own model manager downloads it, so it has no DownloadKind and no
/// progress.
class HandwritingModelTile extends ConsumerWidget {
  const HandwritingModelTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(handwritingModelStateProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DownloadTile(
          provider: handwritingModelStateProvider,
          icon: Icons.draw_outlined,
          title: l10n.downloadsHandwritingTitle,
          subtitle: state.isInstalled
              ? l10n.downloadsHandwritingDownloaded
              : l10n.downloadsHandwritingDescription(
                  size: handwritingModelSize,
                ),
          onDownload: (context) => askThenDownload(
            context,
            handwritingModelSize,
            ref.read(handwritingModelStateProvider.notifier).download,
            body: (size) => context.l10n.handwritingMobileDataBody(size: size),
          ),
          deleteTooltip: l10n.downloadsDeleteHandwritingTooltip,
          deleteTitle: l10n.downloadsDeleteHandwritingTitle,
          deleteBody: l10n.downloadsDeleteHandwritingBody,
        ),
        if (state.outcome case final outcome?)
          DownloadOutcomeText(outcome, kind: null),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: DownloadAttributionText(
            prefix: l10n.downloadsHandwritingAttributionPrefix,
            linkText: 'Google ML Kit',
            url: 'https://developers.google.com/ml-kit',
          ),
        ),
      ],
    );
  }
}
