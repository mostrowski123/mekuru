import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/features/manga/presentation/providers/manga_reader_providers.dart';
import 'package:mekuru/features/reader/data/models/reader_settings.dart';
import 'package:mekuru/features/reader/data/reader_setting_telemetry.dart';
import 'package:mekuru/features/reader/presentation/providers/reader_providers.dart';
import 'package:mekuru/features/reader/presentation/widgets/reader_settings/reader_setting_segments.dart';
import 'package:mekuru/features/settings/data/models/setting_id.dart';
import 'package:mekuru/features/settings/data/services/ocr_server_config.dart'
    show ocrCustomServerSecretStore;
import 'package:mekuru/features/settings/presentation/providers/app_settings_providers.dart';
import 'package:mekuru/features/settings/presentation/widgets/ocr_server_url_dialog.dart';
import 'package:mekuru/features/settings/presentation/widgets/setting_anchor.dart';
import 'package:mekuru/features/settings/presentation/widgets/setting_ui.dart';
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
    final settings = ref.watch(readerSettingsProvider);
    final notifier = ref.read(readerSettingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsReadingSectionManga)),
      body: ListView(
        scrollCacheExtent: SettingHighlight.cacheExtentOf(context),
        children: [
          // ── Defaults: what a manga without its own choice uses ──
          SettingsSectionHeader(title: l10n.settingsReadingHeaderDefaults),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              l10n.settingsReadingMangaDefaultsHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          SettingAnchor(
            SettingId.viewMode,
            child: SettingsSegmentedRow<MangaViewMode>(
              label: l10n.mangaViewModeTitle,
              segments: mangaViewModeSegments(l10n),
              selected: settings.mangaViewMode,
              onSelected: (mode) {
                notifier.setMangaViewMode(mode);
                _changed('view_mode', mode.name);
              },
            ),
          ),
          const SizedBox(height: 16),
          SettingAnchor(
            SettingId.readingDirection,
            child: SettingsSegmentedRow<ReaderDirection>(
              label: l10n.readerReadingDirectionTitle,
              segments: readerDirectionSegments(l10n),
              selected: settings.mangaReadingDirection,
              onSelected: (direction) {
                notifier.setMangaReadingDirection(direction);
                _changed('direction', direction.name);
              },
            ),
          ),
          const SizedBox(height: 16),
          const Divider(),

          // ── Page ──
          SettingsSectionHeader(title: l10n.settingsReadingHeaderPage),
          SettingAnchor(
            SettingId.detectSpreads,
            child: SettingsSwitchRow(
              icon: Icons.import_contacts,
              title: l10n.mangaDetectSpreadsTitle,
              subtitle: l10n.mangaDetectSpreadsSubtitle,
              value: settings.mangaDetectSpreads,
              onChanged: (value) {
                notifier.setMangaDetectSpreads(value);
                _changed('detect_spreads', value);
              },
            ),
          ),
          SettingAnchor(
            SettingId.mangaBackground,
            child: ListTile(
              leading: const Icon(Icons.format_color_fill),
              title: Text(l10n.mangaBackgroundTitle),
              subtitle: Text(
                mangaBackgroundLabel(l10n, settings.mangaBackground),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                AppHaptics.light();
                unawaited(
                  showSettingsOptionPickerSheet<MangaBackground>(
                    context: context,
                    title: l10n.mangaBackgroundTitle,
                    values: MangaBackground.values,
                    selected: settings.mangaBackground,
                    labelOf: (value) => mangaBackgroundLabel(l10n, value),
                    onSelected: (value) {
                      notifier.setMangaBackground(value);
                      _changed('background', value.name);
                    },
                  ),
                );
              },
            ),
          ),
          if (SettingId.whiteThreshold.isShown(ref)) ...[
            const SettingAnchor(
              SettingId.whiteThreshold,
              child: _WhiteThresholdRow(),
            ),
            const SizedBox(height: 16),
          ],
          const Divider(),

          // ── Controls ──
          SettingsSectionHeader(title: l10n.settingsReadingHeaderControls),
          SettingAnchor(
            SettingId.pageTurnEdgeZone,
            child: SettingsSliderRow(
              icon: Icons.touch_app,
              label: l10n.mangaPageTurnEdgeZoneTitle,
              valueLabel: l10n.settingsPercentValue(
                percent: (settings.mangaPageTurnEdgeZoneWidthFraction * 100)
                    .round(),
              ),
              value: settings.mangaPageTurnEdgeZoneWidthFraction,
              min: kMinMangaPageTurnEdgeZoneWidthFraction,
              max: kMaxMangaPageTurnEdgeZoneWidthFraction,
              divisions: 20,
              helperText: l10n.mangaPageTurnEdgeZoneSubtitle,
              onChanged: notifier.setMangaPageTurnEdgeZoneWidthFraction,
              onChangeEnd: (value) =>
                  _changed('edge_zone', (value * 100).round()),
            ),
          ),
          const SizedBox(height: 16),
          const Divider(),

          if (SettingId.customOcrServer.isShown(ref))
            const SettingAnchor(
              SettingId.customOcrServer,
              child: _CustomOcrServerRow(),
            ),
          SettingAnchor(
            SettingId.debugWordOverlay,
            child: SettingsSwitchRow(
              icon: Icons.grid_on,
              title: l10n.mangaDebugWordOverlayTitle,
              subtitle: l10n.mangaDebugWordOverlaySubtitle,
              value: ref.watch(mangaDebugWordOverlayProvider),
              onChanged: (value) {
                ref
                    .read(mangaDebugWordOverlayProvider.notifier)
                    .setEnabled(value);
                _changed('debug_overlay', value);
              },
            ),
          ),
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
    return SettingsSliderRow(
      icon: Icons.tune,
      label: l10n.settingsWhiteThresholdTitle,
      helperText: l10n.settingsWhiteThresholdSubtitle(threshold: threshold),
      value: threshold.toDouble(),
      min: AutoCropWhiteThresholdNotifier.minThreshold.toDouble(),
      max: AutoCropWhiteThresholdNotifier.maxThreshold.toDouble(),
      divisions:
          AutoCropWhiteThresholdNotifier.maxThreshold -
          AutoCropWhiteThresholdNotifier.minThreshold,
      onChanged: ref.read(autoCropWhiteThresholdProvider.notifier).setThreshold,
      onChangeEnd: (value) => MangaSettingsScreen._changed(
        'auto_crop_white_threshold',
        value.round(),
      ),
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
