import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/features/manga/presentation/providers/pro_access_provider.dart';
import 'package:mekuru/features/manga/presentation/widgets/manga_settings_rows.dart';
import 'package:mekuru/features/reader/data/reader_setting_telemetry.dart';
import 'package:mekuru/features/settings/data/services/ocr_server_config.dart'
    show ocrCustomServerSecretStore;
import 'package:mekuru/features/settings/presentation/providers/app_settings_providers.dart';
import 'package:mekuru/features/settings/presentation/widgets/ocr_server_url_dialog.dart';
import 'package:mekuru/l10n/l10n.dart';
import 'package:mekuru/shared/utils/haptics.dart';
import 'package:mekuru/shared/widgets/settings/settings_rows.dart';

/// Reader Settings › Manga: the settings of the manga reader. Auto-Crop is in
/// the reader's quick settings only, since switching it on scans the open
/// book.
class MangaSettingsScreen extends ConsumerWidget {
  const MangaSettingsScreen({super.key});

  static void _changed(String setting, Object value) => logReaderSettingChanged(
    setting,
    value,
    format: 'manga',
    source: ReaderSettingSource.settings,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isProUnlocked = proUnlockedValue(ref.watch(proUnlockedProvider));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsReadingSectionManga)),
      body: ListView(
        children: [
          // ── Defaults: what a manga without its own choice uses ──
          SettingsSectionHeader(title: l10n.settingsReadingHeaderDefaults),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.settingsReadingMangaDefaultsHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                const MangaViewModeRow(onSettingChanged: _changed),
                const SizedBox(height: 16),
                const MangaReadingDirectionRow(onSettingChanged: _changed),
                const SizedBox(height: 16),
              ],
            ),
          ),
          const Divider(),

          // ── Page ──
          SettingsSectionHeader(title: l10n.settingsReadingHeaderPage),
          const MangaDetectSpreadsRow(onSettingChanged: _changed),
          const MangaBackgroundRow(onSettingChanged: _changed),
          if (isProUnlocked) const _WhiteThresholdRow(),
          const Divider(),

          // ── Controls ──
          SettingsSectionHeader(title: l10n.settingsReadingHeaderControls),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: MangaEdgeZoneRow(onSettingChanged: _changed),
          ),
          const SizedBox(height: 8),
          const Divider(),

          if (isProUnlocked) const _CustomOcrServerRow(),
          const MangaDebugWordOverlayRow(onSettingChanged: _changed),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

/// How white a margin must be for Auto-Crop to cut it (Pro).
class _WhiteThresholdRow extends ConsumerWidget {
  const _WhiteThresholdRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final threshold = ref.watch(autoCropWhiteThresholdProvider);
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.tune),
          title: Text(l10n.settingsWhiteThresholdTitle),
          subtitle: Text(
            l10n.settingsWhiteThresholdSubtitle(threshold: threshold),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SettingsSliderRow(
            value: threshold.toDouble(),
            min: AutoCropWhiteThresholdNotifier.minThreshold.toDouble(),
            max: AutoCropWhiteThresholdNotifier.maxThreshold.toDouble(),
            divisions:
                AutoCropWhiteThresholdNotifier.maxThreshold -
                AutoCropWhiteThresholdNotifier.minThreshold,
            sliderLabel: '$threshold',
            onChanged: ref
                .read(autoCropWhiteThresholdProvider.notifier)
                .setThreshold,
            onChangeEnd: (value) => MangaSettingsScreen._changed(
              'auto_crop_white_threshold',
              value.round(),
            ),
          ),
        ),
      ],
    );
  }
}

/// The user's own OCR server (Pro).
class _CustomOcrServerRow extends ConsumerWidget {
  const _CustomOcrServerRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final url = ref.watch(ocrServerUrlProvider);
    return ListTile(
      leading: const Icon(Icons.document_scanner_outlined),
      title: Text(l10n.settingsCustomOcrServerTitle),
      subtitle: Text(
        isUnsetOrBuiltInOcrServerUrl(url)
            ? l10n.settingsCustomOcrServerNotConfigured
            : l10n.settingsCustomOcrServerConfigured(url: url),
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () async {
        AppHaptics.light();
        await _showDialog(context);
      },
    );
  }

  Future<void> _showDialog(BuildContext context) async {
    // Resolved before the awaits: the screen can unmount while they run.
    final container = ProviderScope.containerOf(context, listen: false);
    final savedBearerKey = await ocrCustomServerSecretStore.load() ?? '';
    final currentUrl = container.read(ocrServerUrlProvider);
    if (!context.mounted) return;

    final result =
        await showDialog<
          ({String url, String? bearerKey, bool allowSelfSigned})
        >(
          context: context,
          builder: (_) => OcrServerUrlDialog(
            initialUrl: isUnsetOrBuiltInOcrServerUrl(currentUrl)
                ? ''
                : currentUrl,
            initialBearerKey: savedBearerKey,
            initialAllowSelfSigned: container.read(
              ocrServerAllowSelfSignedProvider,
            ),
          ),
        );
    if (result == null) return;

    await ocrCustomServerSecretStore.save(result.bearerKey!);
    await container
        .read(ocrServerAllowSelfSignedProvider.notifier)
        .setAllowSelfSigned(result.allowSelfSigned);
    container.read(ocrServerUrlProvider.notifier).setUrl(result.url);
  }
}
