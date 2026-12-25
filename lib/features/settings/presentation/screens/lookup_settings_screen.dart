import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/features/reader/data/reader_setting_telemetry.dart';
import 'package:mekuru/features/reader/presentation/providers/reader_providers.dart';
import 'package:mekuru/features/settings/data/models/setting_id.dart';
import 'package:mekuru/features/settings/presentation/providers/app_settings_providers.dart';
import 'package:mekuru/features/settings/presentation/widgets/sentence_translation_rows.dart';
import 'package:mekuru/features/settings/presentation/widgets/setting_anchor.dart';
import 'package:mekuru/features/settings/presentation/widgets/setting_ui.dart';
import 'package:mekuru/l10n/l10n.dart';
import 'package:mekuru/shared/widgets/settings/settings_rows.dart';

/// Reader Settings › Dictionary Popup: how the lookup sheet looks, and what
/// its Sentence tab does.
class LookupSettingsScreen extends ConsumerWidget {
  const LookupSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fontSize = ref.watch(lookupFontSizeProvider);
    final transparent = ref.watch(
      readerSettingsProvider.select((s) => s.mangaTransparentLookup),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsReadingLookupTitle)),
      body: ListView(
        scrollCacheExtent: SettingHighlight.cacheExtentOf(context),
        children: [
          const SizedBox(height: 16),
          SettingAnchor(
            SettingId.lookupFontSize,
            child: SettingsSliderRow(
              icon: Icons.manage_search,
              label: l10n.settingsLookupFontSizeTitle,
              valueLabel: l10n.settingsPointsValue(points: fontSize.round()),
              value: fontSize,
              min: LookupFontSizeNotifier.minSize,
              max: LookupFontSizeNotifier.maxSize,
              divisions: LookupFontSizeNotifier.divisions,
              helperText: l10n.settingsLookupFontSizeHint,
              onChanged: ref.read(lookupFontSizeProvider.notifier).setFontSize,
              onChangeEnd: (value) => logReaderSettingChanged(
                'lookup_font_size',
                value.round(),
                format: 'all',
                source: ReaderSettingSource.settings,
              ),
            ),
          ),
          const SizedBox(height: 8),
          SettingAnchor(
            SettingId.transparentLookup,
            child: SettingsSwitchRow(
              icon: Icons.opacity,
              title: l10n.mangaTransparentLookupTitle,
              subtitle: l10n.mangaTransparentLookupSubtitle,
              value: transparent,
              onChanged: (value) {
                ref
                    .read(readerSettingsProvider.notifier)
                    .setMangaTransparentLookup(value);
                logReaderSettingChanged(
                  'transparent_lookup',
                  value,
                  format: 'manga',
                  source: ReaderSettingSource.settings,
                );
              },
            ),
          ),
          const SettingAnchor(
            SettingId.sentenceTranslation,
            child: SentenceTranslationRow(),
          ),
          if (SettingId.translationModel.isShown(ref))
            const SettingAnchor(
              SettingId.translationModel,
              child: TranslationModelRow(),
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
