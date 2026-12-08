import 'package:material_ui/material_ui.dart';
import 'package:mekuru/l10n/l10n.dart';

/// What a setting's info button says: [body] under [title].
typedef SettingInfo = ({String title, String body});

/// The info button beside a setting. It opens [info], so the setting can say
/// exactly what it does without crowding its row.
class SettingInfoButton extends StatelessWidget {
  const SettingInfoButton({super.key, required this.info, this.color});

  final SettingInfo info;

  /// The icon's colour; by default the row's.
  final Color? color;

  @override
  Widget build(BuildContext context) => IconButton(
    icon: const Icon(Icons.info_outline),
    iconSize: 20,
    color: color,
    visualDensity: VisualDensity.compact,
    tooltip: context.l10n.settingsInfoTooltip,
    onPressed: () => showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(info.title),
        content: SingleChildScrollView(child: Text(info.body)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(context.l10n.commonGotIt),
          ),
        ],
      ),
    ),
  );
}

/// [title] with [info]'s button after it, wrapping with the text, so a
/// large font never pushes the button out of the row.
Widget titleWithInfo(String title, SettingInfo? info, {Color? infoColor}) =>
    info == null
    ? Text(title)
    : Text.rich(
        TextSpan(
          children: [
            TextSpan(text: title),
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: SettingInfoButton(info: info, color: infoColor),
            ),
          ],
        ),
      );
