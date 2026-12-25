import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/features/reader/data/models/reader_settings.dart';
import 'package:mekuru/features/reader/presentation/providers/reader_providers.dart';
import 'package:mekuru/features/reader/presentation/widgets/reader_settings/reader_setting_segments.dart';
import 'package:mekuru/features/wanikani/presentation/widgets/wanikani_furigana_row.dart';
import 'package:mekuru/l10n/l10n.dart';
import 'package:mekuru/shared/widgets/settings/settings_rows.dart';

/// The furigana mode, and the level that goes with the chosen mode. Shown in
/// the EPUB quick settings sheet and on the EPUB settings page.
class FuriganaRows extends ConsumerWidget {
  const FuriganaRows({super.key, required this.onSettingChanged});

  /// Telemetry callback fired once per completed change.
  final void Function(String setting, Object value) onSettingChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final (mode, jlptLevel) = ref.watch(
      readerSettingsProvider.select(
        (s) => (s.furiganaMode, s.furiganaJlptLevel),
      ),
    );
    final notifier = ref.read(readerSettingsProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // One stop for a screen reader, apart from the level below it.
        Semantics(
          container: true,
          child: ListTile(
            key: const Key('reader-furigana-mode'),
            leading: Icon(furiganaModeIcon(mode)),
            title: Text(l10n.readerFuriganaTitle),
            trailing: Text(
              furiganaModeLabel(l10n, mode),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            onTap: () => showSettingsOptionPickerSheet<FuriganaMode>(
              context: context,
              title: l10n.readerFuriganaTitle,
              values: FuriganaMode.values,
              selected: mode,
              labelOf: (mode) => furiganaModeLabel(l10n, mode),
              iconOf: furiganaModeIcon,
              onSelected: (chosen) {
                notifier.setFuriganaMode(chosen);
                onSettingChanged('furigana_mode', chosen.name);
              },
            ),
          ),
        ),
        if (mode == FuriganaMode.aboveLevel)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: SettingsSegmentedRow<int>(
              label: l10n.readerFuriganaJlptLevelTitle,
              segments: furiganaJlptLevelSegments(),
              selected: jlptLevel,
              onSelected: (level) {
                notifier.setFuriganaJlptLevel(level);
                onSettingChanged('furigana_jlpt_level', level);
              },
            ),
          ),
        if (mode == FuriganaMode.wanikani)
          WanikaniFuriganaRow(onSettingChanged: onSettingChanged),
      ],
    );
  }
}
