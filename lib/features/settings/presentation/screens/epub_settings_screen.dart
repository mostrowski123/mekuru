import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/features/reader/data/models/reader_settings.dart';
import 'package:mekuru/features/reader/data/reader_setting_telemetry.dart';
import 'package:mekuru/features/reader/presentation/providers/reader_providers.dart';
import 'package:mekuru/features/reader/presentation/providers/user_font_providers.dart';
import 'package:mekuru/features/reader/presentation/widgets/reader_settings/furigana_rows.dart';
import 'package:mekuru/features/reader/presentation/widgets/reader_settings/reader_font_picker.dart';
import 'package:mekuru/features/reader/presentation/widgets/reader_settings/reader_setting_segments.dart';
import 'package:mekuru/features/settings/data/models/setting_id.dart';
import 'package:mekuru/features/settings/presentation/widgets/setting_anchor.dart';
import 'package:mekuru/features/settings/presentation/widgets/setting_ui.dart';
import 'package:mekuru/l10n/l10n.dart';
import 'package:mekuru/shared/utils/haptics.dart';
import 'package:mekuru/shared/widgets/settings/settings_rows.dart';

/// Reader Settings › EPUB: every setting of the EPUB reader, for all books.
/// The quick settings sheet has the few of them that change while reading.
class EpubSettingsScreen extends ConsumerWidget {
  const EpubSettingsScreen({super.key});

  static void _changed(String setting, Object value) => logReaderSettingChanged(
    setting,
    value,
    format: 'epub',
    source: ReaderSettingSource.settings,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(readerSettingsProvider);
    final notifier = ref.read(readerSettingsProvider.notifier);
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsReadingSectionEpub)),
      body: ListView(
        scrollCacheExtent: SettingHighlight.cacheExtentOf(context),
        children: [
          // ── Text ──
          SettingsSectionHeader(title: l10n.settingsReadingHeaderText),
          SettingAnchor(
            SettingId.fontSize,
            child: SettingsSliderRow(
              icon: Icons.text_fields,
              label: l10n.settingsFontSizeTitle,
              valueLabel: l10n.settingsPointsValue(
                points: settings.fontSize.round(),
              ),
              value: settings.fontSize,
              min: kMinReaderFontSize,
              max: kMaxReaderFontSize,
              divisions: kReaderFontSizeDivisions,
              onChanged: notifier.setFontSize,
              onChangeEnd: (value) => _changed('font_size', value.round()),
            ),
          ),
          SettingAnchor(
            SettingId.font,
            child: ListTile(
              leading: const Icon(Icons.font_download_outlined),
              title: Text(l10n.settingsFontFamilyTitle),
              subtitle: Text(
                readerFontChoiceLabel(
                  l10n,
                  settings,
                  ref.watch(userFontsProvider).value ?? const [],
                ),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                AppHaptics.light();
                unawaited(
                  showReaderFontPicker(context, onSettingChanged: _changed),
                );
              },
            ),
          ),
          SettingAnchor(
            SettingId.lineSpacing,
            child: SettingsSliderRow(
              icon: Icons.format_line_spacing,
              label: l10n.settingsLineSpacingTitle,
              valueLabel: settings.lineHeight == kBookLineHeight
                  ? l10n.settingsSpacingBook
                  : l10n.settingsLineSpacingValue(value: settings.lineHeight),
              value: settings.lineHeight,
              min: kBookLineHeight,
              max: kMaxReaderLineHeight,
              divisions: kReaderLineHeightDivisions,
              onChanged: notifier.setLineHeight,
              onChangeEnd: (value) =>
                  _changed('line_height', (value * 100).round()),
            ),
          ),
          SettingAnchor(
            SettingId.letterSpacing,
            child: SettingsSliderRow(
              icon: Icons.space_bar,
              label: l10n.settingsLetterSpacingTitle,
              valueLabel: settings.letterSpacing == 0
                  ? l10n.settingsSpacingBook
                  : l10n.settingsLetterSpacingValue(
                      percent: (settings.letterSpacing * 100).round(),
                    ),
              value: settings.letterSpacing,
              min: 0,
              max: kMaxReaderLetterSpacing,
              divisions: kReaderLetterSpacingDivisions,
              onChanged: notifier.setLetterSpacing,
              onChangeEnd: (value) =>
                  _changed('letter_spacing', (value * 100).round()),
            ),
          ),
          const Divider(),

          // ── Page ──
          SettingsSectionHeader(title: l10n.settingsReadingHeaderPage),
          SettingAnchor(
            SettingId.colorMode,
            child: ListTile(
              leading: const Icon(Icons.color_lens_outlined),
              title: Text(l10n.settingsColorModeTitle),
              subtitle: Text(colorModeLabel(l10n, settings.colorMode)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                AppHaptics.light();
                unawaited(
                  showSettingsOptionPickerSheet(
                    context: context,
                    title: l10n.settingsColorModeTitle,
                    values: ColorMode.values,
                    selected: settings.colorMode,
                    labelOf: (mode) => colorModeLabel(l10n, mode),
                    iconOf: colorModeIcon,
                    onSelected: (mode) {
                      notifier.setColorMode(mode);
                      _changed('color_mode', mode.name);
                    },
                  ),
                );
              },
            ),
          ),
          if (SettingId.sepiaIntensity.isShown(ref))
            SettingAnchor(
              SettingId.sepiaIntensity,
              child: SettingsSliderRow(
                icon: Icons.coffee,
                label: l10n.settingsSepiaIntensityTitle,
                value: settings.sepiaIntensity,
                min: 0.0,
                max: 1.0,
                onChanged: notifier.setSepiaIntensity,
                onChangeEnd: (value) =>
                    _changed('sepia_intensity', (value * 100).round()),
              ),
            ),
          SettingAnchor(
            SettingId.horizontalMargin,
            child: SettingsSliderRow(
              label: l10n.settingsHorizontalMarginTitle,
              valueLabel: l10n.settingsPixelsValue(
                pixels: settings.horizontalPadding,
              ),
              value: settings.horizontalPadding.toDouble(),
              min: 0,
              max: 100,
              divisions: 20,
              onChanged: (value) =>
                  notifier.setHorizontalPadding(value.round()),
              onChangeEnd: (value) =>
                  _changed('horizontal_margin', value.round()),
            ),
          ),
          SettingAnchor(
            SettingId.verticalMargin,
            child: SettingsSliderRow(
              label: l10n.settingsVerticalMarginTitle,
              valueLabel: l10n.settingsPixelsValue(
                pixels: settings.verticalPadding,
              ),
              value: settings.verticalPadding.toDouble(),
              min: 0,
              max: 100,
              divisions: 20,
              onChanged: (value) => notifier.setVerticalPadding(value.round()),
              onChangeEnd: (value) =>
                  _changed('vertical_margin', value.round()),
            ),
          ),
          SettingAnchor(
            SettingId.scrollView,
            child: SettingsSwitchRow(
              icon: Icons.swipe_outlined,
              title: l10n.readerScrollViewTitle,
              subtitle: l10n.readerScrollViewSubtitle,
              value: settings.scrollView,
              onChanged: (value) {
                notifier.setScrollView(value);
                _changed('scroll_view', value);
              },
            ),
          ),
          SettingAnchor(
            SettingId.splitVerticalText,
            child: SettingsSwitchRow(
              icon: Icons.table_rows_outlined,
              title: l10n.readerSplitVerticalTextTitle,
              subtitle: l10n.readerSplitVerticalTextSubtitle,
              value: settings.splitVerticalText,
              // Split text only lays out pages; scroll view has none.
              onChanged: settings.scrollView
                  ? null
                  : (value) {
                      notifier.setSplitVerticalText(value);
                      _changed('split_vertical_text', value);
                    },
            ),
          ),
          SettingAnchor(
            SettingId.twoPages,
            child: SettingsSwitchRow(
              icon: Icons.chrome_reader_mode_outlined,
              title: l10n.readerTwoPageTitle,
              value: settings.epubTwoPage,
              // Two pages side by side are pages; scroll view has none.
              onChanged: settings.scrollView
                  ? null
                  : (value) {
                      notifier.setEpubTwoPage(value);
                      _changed('epub_two_page', value);
                    },
            ),
          ),
          const Divider(),

          // ── Furigana ──
          SettingsSectionHeader(title: l10n.readerFuriganaTitle),
          const SettingAnchor(
            SettingId.furigana,
            child: FuriganaRows(onSettingChanged: _changed),
          ),
          SettingAnchor(
            SettingId.smallKanaFurigana,
            child: SettingsSwitchRow(
              icon: Icons.text_decrease,
              title: l10n.readerSmallKanaFuriganaTitle,
              subtitle: l10n.readerSmallKanaFuriganaSubtitle,
              info: l10n.readerSmallKanaFuriganaInfo,
              value: settings.smallKanaFurigana,
              onChanged: (value) {
                notifier.setSmallKanaFurigana(value);
                _changed('small_kana_furigana', value);
              },
            ),
          ),
          const Divider(),

          // ── Controls ──
          SettingsSectionHeader(title: l10n.settingsReadingHeaderControls),
          SettingAnchor(
            SettingId.swipeSensitivity,
            child: SettingsSliderRow(
              icon: Icons.swipe,
              label: l10n.settingsSwipeSensitivityTitle,
              valueLabel: l10n.settingsPercentValue(
                percent: (settings.swipeSensitivity * 100).round(),
              ),
              value: settings.swipeSensitivity,
              min: 0.01,
              max: 0.20,
              divisions: 19,
              helperText: l10n.settingsSwipeSensitivityHint,
              onChanged: notifier.setSwipeSensitivity,
              onChangeEnd: (value) =>
                  _changed('swipe_sensitivity', (value * 100).round()),
            ),
          ),
          SettingAnchor(
            SettingId.disableLinks,
            child: SettingsSwitchRow(
              icon: Icons.link_off,
              title: l10n.readerDisableLinksTitle,
              subtitle: l10n.readerDisableLinksSubtitle,
              value: settings.disableLinks,
              onChanged: (value) {
                notifier.setDisableLinks(value);
                _changed('disable_links', value);
              },
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
