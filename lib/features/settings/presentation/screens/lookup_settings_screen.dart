import 'package:material_ui/material_ui.dart';
import 'package:mekuru/features/manga/presentation/widgets/manga_settings_rows.dart';
import 'package:mekuru/features/reader/data/reader_setting_telemetry.dart';
import 'package:mekuru/features/reader/presentation/widgets/reader_settings/lookup_font_size_row.dart';
import 'package:mekuru/l10n/l10n.dart';

/// Reader Settings › Dictionary Popup: how the lookup sheet looks.
class LookupSettingsScreen extends StatelessWidget {
  const LookupSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.settingsReadingLookupTitle)),
    body: ListView(
      children: [
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: LookupFontSizeRow(
            onSettingChanged: (setting, value) => logReaderSettingChanged(
              setting,
              value,
              format: 'all',
              source: ReaderSettingSource.settings,
            ),
          ),
        ),
        MangaTransparentLookupRow(
          onSettingChanged: (setting, value) => logReaderSettingChanged(
            setting,
            value,
            format: 'manga',
            source: ReaderSettingSource.settings,
          ),
        ),
        const SizedBox(height: 16),
      ],
    ),
  );
}
