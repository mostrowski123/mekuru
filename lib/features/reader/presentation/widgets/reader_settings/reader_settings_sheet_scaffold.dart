import 'package:material_ui/material_ui.dart';
import 'package:mekuru/l10n/l10n.dart';
import 'package:mekuru/shared/widgets/app_sheet.dart';
import 'package:mekuru/shared/widgets/settings/settings_rows.dart';

/// Opens a reader's quick settings. The sheet is as tall as its content, up
/// to most of the screen; past that it scrolls.
Future<void> showReaderSettingsSheet({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  return showAppSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: builder,
  );
}

/// Scaffold of the readers' quick settings: the title, a [SettingsScopeBox]
/// for each scope, and a row to the settings that aren't quick.
///
/// Only what people change while reading belongs here. Everything else has
/// its place on the pages of Settings › Reader Settings.
class ReaderSettingsSheetScaffold extends StatelessWidget {
  const ReaderSettingsSheetScaffold({
    super.key,
    required this.children,
    required this.onOpenAllSettings,
  });

  final List<SettingsScopeBox> children;

  /// Opens the settings page of the book's format.
  final VoidCallback onOpenAllSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      child: ListTileTheme.merge(
        // 48 high instead of 56, still a full tap target.
        visualDensity: const VisualDensity(vertical: -2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
              child: Text(
                l10n.readerQuickSettings,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  ...children,
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 32),
                    leading: const Icon(Icons.tune),
                    title: Text(l10n.readerAllSettings),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: onOpenAllSettings,
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A box of quick settings that says which books they change. Its label and
/// outline carry that, not its colour: an e-ink screen shows no tint.
class SettingsScopeBox extends StatelessWidget {
  /// Settings shared by every book.
  const SettingsScopeBox.allBooks({super.key, required this.children})
    : _thisBookOnly = false;

  /// Settings the open book keeps for itself.
  const SettingsScopeBox.thisBook({super.key, required this.children})
    : _thisBookOnly = true;

  final bool _thisBookOnly;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Material(
        color: colors.surfaceContainerHigh,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: _thisBookOnly ? colors.primary : colors.outlineVariant,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SettingsSectionHeader(
                title: _thisBookOnly
                    ? l10n.readerOnlyThisBook
                    : l10n.settingsReadingSectionShared,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              ),
              // What a list gives each of its children: a row paints on its
              // own, and is one stop for a screen reader instead of melting
              // into the box.
              for (final child in children)
                RepaintBoundary(
                  child: Semantics(container: true, child: child),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
