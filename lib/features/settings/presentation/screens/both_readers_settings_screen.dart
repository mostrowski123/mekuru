import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/features/reader/data/models/reader_settings.dart';
import 'package:mekuru/features/reader/data/reader_setting_telemetry.dart';
import 'package:mekuru/features/reader/presentation/providers/reader_providers.dart';
import 'package:mekuru/features/reader/presentation/widgets/reader_settings/reader_setting_segments.dart';
import 'package:mekuru/features/settings/data/models/setting_id.dart';
import 'package:mekuru/features/settings/presentation/providers/app_settings_providers.dart';
import 'package:mekuru/features/settings/presentation/widgets/setting_anchor.dart';
import 'package:mekuru/features/settings/presentation/widgets/setting_ui.dart';
import 'package:mekuru/l10n/l10n.dart';
import 'package:mekuru/shared/widgets/settings/settings_rows.dart';

/// Reader Settings › Both Readers: what the EPUB and the manga reader share.
class BothReadersSettingsScreen extends ConsumerWidget {
  const BothReadersSettingsScreen({super.key});

  static void _changed(String setting, Object value) => logReaderSettingChanged(
    setting,
    value,
    format: 'all',
    source: ReaderSettingSource.settings,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(readerSettingsProvider);
    final notifier = ref.read(readerSettingsProvider.notifier);
    final lowRamMode = ref.watch(lowRamModeProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsReadingBothTitle)),
      body: ListView(
        scrollCacheExtent: SettingHighlight.cacheExtentOf(context),
        children: [
          const SizedBox(height: 8),
          SettingAnchor(
            SettingId.keepScreenOn,
            child: SettingsSwitchRow(
              icon: Icons.lightbulb_outline,
              title: l10n.settingsKeepScreenOnTitle,
              subtitle: l10n.settingsKeepScreenOnSubtitle,
              value: settings.keepScreenOn,
              onChanged: (value) {
                notifier.setKeepScreenOn(value);
                _changed('keep_screen_on', value);
              },
            ),
          ),
          // Low RAM mode turns animations off without changing the setting.
          SettingAnchor(
            SettingId.animations,
            child: SettingsSwitchRow(
              icon: Icons.animation,
              title: l10n.readerAnimationsTitle,
              subtitle: lowRamMode
                  ? l10n.lowRamModeOffHere
                  : l10n.readerAnimationsSubtitle,
              value: settings.readerAnimations && !lowRamMode,
              onChanged: lowRamMode
                  ? null
                  : (value) {
                      notifier.setReaderAnimations(value);
                      _changed('animations', value);
                    },
            ),
          ),
          if (SettingId.volumeButtons.isShown(ref))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: SettingAnchor(
                SettingId.volumeButtons,
                child: SettingsSegmentedRow<VolumeKeyPageTurn>(
                  label: l10n.readerVolumeKeysTitle,
                  segments: volumeKeyPageTurnSegments(l10n),
                  selected: settings.volumeKeyPageTurn,
                  onSelected: (value) {
                    notifier.setVolumeKeyPageTurn(value);
                    _changed('volume_keys', value.name);
                  },
                ),
              ),
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
