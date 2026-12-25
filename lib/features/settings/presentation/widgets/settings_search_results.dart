import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/features/settings/data/models/setting_id.dart';
import 'package:mekuru/features/settings/data/services/settings_search.dart';
import 'package:mekuru/features/settings/presentation/widgets/setting_ui.dart';
import 'package:mekuru/l10n/generated/app_localizations.dart';
import 'package:mekuru/l10n/l10n.dart';

/// The settings that match [query], which Settings shows in place of its
/// sections: each with where it is.
class SettingsSearchResults extends ConsumerWidget {
  const SettingsSearchResults({
    super.key,
    required this.query,
    required this.onOpen,
  });

  final String query;
  final ValueChanged<SettingId> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final found = searchSettings(query, l10n, isShown: (id) => id.isShown(ref));
    if (found.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          l10n.settingsSearchNoMatches(query: query),
          textAlign: TextAlign.center,
        ),
      );
    }
    return Column(
      children: [
        const SizedBox(height: 8),
        for (final id in found)
          ListTile(
            title: Text(id.texts(l10n).title),
            subtitle: Text(id.place.path(l10n)),
            onTap: () => onOpen(id),
          ),
      ],
    );
  }
}

/// The settings that match [query] in the app's language or, only when it
/// has none, in any of the others: people know a setting by the name another
/// app gave it, and the app can be in the language they are learning.
List<SettingId> searchSettings(
  String query,
  AppLocalizations l10n, {
  required bool Function(SettingId id) isShown,
}) {
  final shown = SettingId.values.where(isShown).toList();
  List<SettingId> searchIn(Iterable<AppLocalizations> languages) =>
      matchSettings(query, [
        for (final language in languages)
          for (final id in shown)
            if (id.texts(language) case SettingTexts(:final title, :final more))
              SettingSearchEntry(
                id,
                title: title,
                more: more,
                path: id.place.path(language),
              ),
      ]);
  final found = searchIn([l10n]);
  return found.isNotEmpty
      ? found
      : searchIn(AppLocalizations.supportedLocales.map(lookupAppLocalizations));
}
