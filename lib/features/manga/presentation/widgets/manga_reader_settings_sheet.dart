import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mekuru/features/manga/presentation/providers/pro_access_provider.dart';
import 'package:mekuru/features/reader/data/models/reader_settings.dart';
import 'package:mekuru/features/reader/presentation/providers/reader_providers.dart';
import 'package:mekuru/features/reader/presentation/widgets/reader_settings/reader_brightness_row.dart';
import 'package:mekuru/features/reader/presentation/widgets/reader_settings/reader_setting_segments.dart';
import 'package:mekuru/features/reader/presentation/widgets/reader_settings/reader_settings_sheet_scaffold.dart';
import 'package:mekuru/l10n/l10n.dart';
import 'package:mekuru/shared/utils/haptics.dart';
import 'package:mekuru/shared/widgets/settings/settings_rows.dart';

/// Quick settings of the manga reader. The rest are on `MangaSettingsScreen`.
class MangaReaderSettingsSheet extends ConsumerWidget {
  const MangaReaderSettingsSheet({
    super.key,
    required this.hasComputedAutoCrop,
    required this.onAutoCropToggled,
    required this.onAutoCropRerun,
    required this.onUnlockPro,
    required this.onSettingChanged,
    required this.onOpenAllSettings,
    required this.bookDirection,
    required this.bookViewMode,
    required this.spreadShift,
  });

  /// Whether this book already has computed crop bounds (enables re-run).
  final bool hasComputedAutoCrop;

  /// Called with the new value when the Pro auto-crop switch is toggled;
  /// owns the crop-computation flow.
  final ValueChanged<bool> onAutoCropToggled;

  final VoidCallback onAutoCropRerun;

  /// Called when a non-Pro user taps Unlock (after the sheet closes itself).
  final VoidCallback onUnlockPro;

  /// Telemetry callback fired once per completed setting change.
  final void Function(String setting, Object value) onSettingChanged;

  final VoidCallback onOpenAllSettings;

  /// This book's own page direction. Null follows the setting for all manga,
  /// until one is picked here.
  final ValueNotifier<ReaderDirection?> bookDirection;

  /// This book's own view mode, null like [bookDirection].
  final ValueNotifier<MangaViewMode?> bookViewMode;

  /// This book's "Shift pairs by one page", shown in Spread view only.
  final ValueNotifier<bool> spreadShift;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListenableBuilder(
    listenable: Listenable.merge([bookViewMode, bookDirection, spreadShift]),
    builder: (context, _) => _sheet(context, ref),
  );

  Widget _sheet(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final settings = ref.watch(readerSettingsProvider);
    final isProUnlocked = proUnlockedValue(ref.watch(proUnlockedProvider));

    // A book without its own choice shows the one for all manga.
    final viewMode = bookViewMode.value ?? settings.mangaViewMode;

    return ReaderSettingsSheetScaffold(
      onOpenAllSettings: onOpenAllSettings,
      children: [
        SettingsScopeBox.allBooks(
          children: [
            ReaderBrightnessRow(onSettingChanged: onSettingChanged),
            if (isProUnlocked)
              SettingsSwitchRow(
                icon: Icons.crop,
                title: l10n.proFeatureAutoCropTitle,
                subtitle: l10n.mangaAutoCropSubtitle,
                info: l10n.mangaAutoCropInfo,
                value: settings.mangaAutoCrop,
                onChanged: (value) {
                  onAutoCropToggled(value);
                  onSettingChanged('auto_crop', value);
                },
              )
            else
              ListTile(
                enabled: false,
                leading: Icon(
                  Icons.crop,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                title: SettingTitle(
                  l10n.proFeatureAutoCropTitle,
                  info: l10n.mangaAutoCropInfo,
                ),
                subtitle: Text(l10n.mangaAutoCropSubtitle),
                trailing: TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    onUnlockPro();
                  },
                  child: Text(l10n.commonUnlock),
                ),
              ),
            if (isProUnlocked && settings.mangaAutoCrop && hasComputedAutoCrop)
              ListTile(
                leading: const Icon(Icons.refresh),
                title: Text(l10n.mangaAutoCropRerunTitle),
                subtitle: Text(l10n.mangaAutoCropRerunSubtitle),
                onTap: () {
                  AppHaptics.light();
                  onAutoCropRerun();
                },
              ),
          ],
        ),
        SettingsScopeBox.thisBook(
          children: [
            SettingsSegmentedRow<MangaViewMode>(
              label: l10n.mangaViewModeTitle,
              segments: mangaViewModeSegments(l10n),
              selected: viewMode,
              onSelected: (mode) {
                bookViewMode.value = mode;
                onSettingChanged('view_mode', mode.name);
              },
            ),
            const SizedBox(height: 12),
            SettingsSegmentedRow<ReaderDirection>(
              label: l10n.readerReadingDirectionTitle,
              segments: readerDirectionSegments(l10n),
              selected: bookDirection.value ?? settings.mangaReadingDirection,
              onSelected: (direction) {
                bookDirection.value = direction;
                onSettingChanged('book_direction', direction.name);
              },
            ),
            if (viewMode == MangaViewMode.twoPageSpread)
              SettingsSwitchRow(
                icon: Icons.swap_horiz,
                title: l10n.mangaShiftSpreadsTitle,
                subtitle: l10n.mangaShiftSpreadsSubtitle,
                value: spreadShift.value,
                onChanged: (value) {
                  spreadShift.value = value;
                  onSettingChanged('shift_spreads', value);
                },
              ),
          ],
        ),
      ],
    );
  }
}
