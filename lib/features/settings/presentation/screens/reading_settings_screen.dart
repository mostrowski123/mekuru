import 'package:material_ui/material_ui.dart';
import 'package:mekuru/core/platform/capabilities.dart';
import 'package:mekuru/features/settings/presentation/screens/both_readers_settings_screen.dart';
import 'package:mekuru/features/settings/presentation/screens/epub_settings_screen.dart';
import 'package:mekuru/features/settings/presentation/screens/lookup_settings_screen.dart';
import 'package:mekuru/features/settings/presentation/screens/manga_settings_screen.dart';
import 'package:mekuru/l10n/l10n.dart';
import 'package:mekuru/shared/utils/app_routes.dart';
import 'package:mekuru/shared/utils/haptics.dart';

/// Settings › Reader Settings: a short page for each part of the readers.
/// These settings are for every book; the quick settings sheet over an open
/// book repeats the few that change while reading, and has the ones a book
/// keeps for itself.
class ReadingSettingsScreen extends StatelessWidget {
  const ReadingSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = Theme.of(context).colorScheme.primary;

    Widget page({
      required IconData icon,
      required String title,
      required String subtitle,
      required Route<void> Function() route,
    }) => ListTile(
      leading: Icon(icon, color: color),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        AppHaptics.light();
        Navigator.of(context).push(route());
      },
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsReadingTitle)),
      body: ListView(
        children: [
          page(
            icon: Icons.menu_book_outlined,
            title: l10n.settingsReadingSectionEpub,
            subtitle: l10n.settingsReadingEpubSubtitle,
            route: () =>
                namedRoute('epub_settings', (_) => const EpubSettingsScreen()),
          ),
          page(
            icon: Icons.auto_stories_outlined,
            title: l10n.settingsReadingSectionManga,
            subtitle: l10n.settingsReadingMangaSubtitle,
            route: () => namedRoute(
              'manga_settings',
              (_) => const MangaSettingsScreen(),
            ),
          ),
          page(
            icon: Icons.manage_search,
            title: l10n.settingsReadingLookupTitle,
            subtitle: l10n.settingsReadingLookupSubtitle,
            route: () => namedRoute(
              'lookup_settings',
              (_) => const LookupSettingsScreen(),
            ),
          ),
          page(
            icon: Icons.tune,
            title: l10n.settingsReadingBothTitle,
            subtitle: switch (wording) {
              Wording.android => l10n.settingsReadingBothSubtitle,
              Wording.ios => l10n.settingsReadingBothSubtitleIos,
            },
            route: () => namedRoute(
              'both_readers_settings',
              (_) => const BothReadersSettingsScreen(),
            ),
          ),
        ],
      ),
    );
  }
}
