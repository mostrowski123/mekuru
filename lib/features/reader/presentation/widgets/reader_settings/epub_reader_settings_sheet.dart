import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/features/reader/data/models/reader_settings.dart';
import 'package:mekuru/features/reader/presentation/providers/reader_providers.dart';
import 'package:mekuru/features/reader/presentation/widgets/reader_settings/furigana_rows.dart';
import 'package:mekuru/features/reader/presentation/widgets/reader_settings/reader_brightness_row.dart';
import 'package:mekuru/features/reader/presentation/widgets/reader_settings/reader_setting_segments.dart';
import 'package:mekuru/features/reader/presentation/widgets/reader_settings/reader_settings_sheet_scaffold.dart';
import 'package:mekuru/l10n/l10n.dart';
import 'package:mekuru/shared/widgets/settings/settings_rows.dart';

/// Quick settings of the EPUB reader. The rest are on `EpubSettingsScreen`.
class EpubReaderSettingsSheet extends ConsumerWidget {
  const EpubReaderSettingsSheet({
    super.key,
    required this.onSettingChanged,
    required this.onOpenAllSettings,
  });

  /// Telemetry callback fired once per completed setting change.
  final void Function(String setting, Object value) onSettingChanged;

  final VoidCallback onOpenAllSettings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(readerSettingsProvider);
    final notifier = ref.read(readerSettingsProvider.notifier);
    final styledVertical = notifier.styledVerticalForCurrentBook;

    return ReaderSettingsSheetScaffold(
      onOpenAllSettings: onOpenAllSettings,
      children: [
        SettingsScopeBox.allBooks(
          children: [
            Padding(
              padding: SettingsScopeBox.rowPadding,
              child: SettingsSliderRow(
                name: l10n.settingsFontSizeTitle,
                leadingSliderIcon: Icons.text_fields,
                trailing: Text('${settings.fontSize.round()}'),
                value: settings.fontSize,
                min: kMinReaderFontSize,
                max: kMaxReaderFontSize,
                divisions: kReaderFontSizeDivisions,
                sliderLabel: '${settings.fontSize.round()}',
                onChanged: notifier.setFontSize,
                // onChangeEnd so a drag logs once, not per tick.
                onChangeEnd: (value) =>
                    onSettingChanged('font_size', value.round()),
              ),
            ),
            Padding(
              padding: SettingsScopeBox.rowPadding,
              child: SettingsSegmentedRow<ColorMode>(
                segments: colorModeSegments(l10n),
                selected: settings.colorMode,
                onSelected: (mode) {
                  notifier.setColorMode(mode);
                  onSettingChanged('color_mode', mode.name);
                },
              ),
            ),
            if (settings.colorMode == ColorMode.sepia)
              Padding(
                padding: SettingsScopeBox.rowPadding,
                child: SettingsSliderRow(
                  name: l10n.settingsSepiaIntensityTitle,
                  value: settings.sepiaIntensity,
                  min: 0.0,
                  max: 1.0,
                  leadingSliderIcon: Icons.coffee,
                  trailingSliderIcon: Icons.local_fire_department,
                  onChanged: notifier.setSepiaIntensity,
                  onChangeEnd: (value) => onSettingChanged(
                    'sepia_intensity',
                    (value * 100).round(),
                  ),
                ),
              ),
            Padding(
              padding: SettingsScopeBox.rowPadding,
              child: ReaderBrightnessRow(onSettingChanged: onSettingChanged),
            ),
            SettingsSwitchRow(
              icon: Icons.swipe_outlined,
              title: l10n.readerScrollViewTitle,
              value: settings.scrollView,
              onChanged: (value) {
                notifier.setScrollView(value);
                onSettingChanged('scroll_view', value);
              },
            ),
            FuriganaRows(onSettingChanged: onSettingChanged),
          ],
        ),
        SettingsScopeBox.thisBook(
          children: [
            SettingsSwitchRow(
              icon: Icons.text_rotation_angledown,
              title: l10n.readerVerticalTextTitle,
              value: settings.verticalText,
              onChanged: (value) {
                notifier.setVerticalText(value);
                onSettingChanged('vertical_text', value);
              },
            ),
            // The switch is set the other way from how the book is styled.
            if (styledVertical != null &&
                settings.verticalText != styledVertical)
              _Note(
                settings.verticalText
                    ? l10n.readerVerticalTextNonNativeWarning
                    : l10n.readerHorizontalTextNonNativeWarning,
              ),
            const SizedBox(height: 4),
            Padding(
              padding: SettingsScopeBox.rowPadding,
              child: SettingsSegmentedRow<ReaderDirection>(
                label: l10n.readerReadingDirectionTitle,
                segments: readerDirectionSegments(l10n),
                selected: settings.readingDirection,
                onSelected: (direction) {
                  notifier.setReadingDirection(direction);
                  onSettingChanged('direction', direction.name);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline,
            size: 16,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
