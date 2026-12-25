import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mekuru/features/settings/data/models/setting_id.dart';
import 'package:mekuru/features/settings/presentation/widgets/setting_anchor.dart';
import 'package:mekuru/features/settings/presentation/widgets/setting_ui.dart';
import 'package:mekuru/l10n/l10n.dart';
import 'package:mekuru/shared/utils/haptics.dart';

/// The row of a setting that leads somewhere: to the page it opens, or to
/// what [onTap] shows.
class SettingLinkRow extends StatelessWidget {
  const SettingLinkRow(
    this.id, {
    super.key,
    required this.icon,
    this.iconColor,
    required this.subtitle,
    this.trailing = const Icon(Icons.chevron_right),
    this.onTap,
  });

  final SettingId id;
  final IconData icon;

  /// The theme's primary color by default.
  final Color? iconColor;
  final String subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => SettingAnchor(
    id,
    child: ListTile(
      leading: Icon(
        icon,
        color: iconColor ?? Theme.of(context).colorScheme.primary,
      ),
      title: Text(id.texts(context.l10n).title),
      subtitle: Text(subtitle),
      trailing: trailing,
      onTap: () {
        AppHaptics.light();
        if (onTap case final onTap?) {
          onTap();
        } else {
          unawaited(Navigator.of(context).push(id.opens!.route()));
        }
      },
    ),
  );
}
