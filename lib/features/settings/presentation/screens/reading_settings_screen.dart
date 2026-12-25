import 'package:material_ui/material_ui.dart';
import 'package:mekuru/core/platform/capabilities.dart';
import 'package:mekuru/features/settings/data/models/setting_id.dart';
import 'package:mekuru/features/settings/presentation/widgets/setting_anchor.dart';
import 'package:mekuru/features/settings/presentation/widgets/setting_link_row.dart';
import 'package:mekuru/l10n/l10n.dart';

/// Settings › Reader Settings: a short page for each part of the readers.
/// These settings are for every book; the quick settings sheet over an open
/// book repeats the few that change while reading, and has the ones a book
/// keeps for itself.
class ReadingSettingsScreen extends StatelessWidget {
  const ReadingSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsReadingTitle)),
      body: ListView(
        scrollCacheExtent: SettingHighlight.cacheExtentOf(context),
        children: [
          SettingLinkRow(
            SettingId.epub,
            icon: Icons.menu_book_outlined,
            subtitle: l10n.settingsReadingEpubSubtitle,
          ),
          SettingLinkRow(
            SettingId.manga,
            icon: Icons.auto_stories_outlined,
            subtitle: l10n.settingsReadingMangaSubtitle,
          ),
          SettingLinkRow(
            SettingId.dictionaryPopup,
            icon: Icons.manage_search,
            subtitle: l10n.settingsReadingLookupSubtitle,
          ),
          SettingLinkRow(
            SettingId.bothReaders,
            icon: Icons.tune,
            subtitle: switch (wording) {
              Wording.android => l10n.settingsReadingBothSubtitle,
              Wording.ios => l10n.settingsReadingBothSubtitleIos,
            },
          ),
        ],
      ),
    );
  }
}
