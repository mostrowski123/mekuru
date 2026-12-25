import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/l10n/l10n.dart';
import 'package:mekuru/shared/utils/haptics.dart';
import 'package:mekuru/shared/widgets/app_sheet.dart';

/// Section header shared by the settings screens and reader settings sheets.
class SettingsSectionHeader extends StatelessWidget {
  const SettingsSectionHeader({
    super.key,
    required this.title,
    this.padding = const EdgeInsets.fromLTRB(16, 16, 16, 8),
  });

  final String title;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: padding,
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// The horizontal inset of a [ListTile], for the rows below that aren't one.
const _tileInset = EdgeInsets.symmetric(horizontal: 16);

/// A slider under a row with its name and value, or, when [compact], on one
/// line with its icon and value. Inset like a [ListTile]. Fires a light
/// haptic per change.
class SettingsSliderRow extends StatelessWidget {
  const SettingsSliderRow({
    super.key,
    this.icon,
    required this.label,
    this.valueLabel,
    this.compact = false,
    required this.value,
    required this.min,
    required this.max,
    this.divisions,
    this.helperText,
    this.trailing,
    required this.onChanged,
    this.onChangeEnd,
  });

  final IconData? icon;

  /// The setting's name. A [compact] row shows only its icon, and the name
  /// on a long press; screen readers read it either way.
  final String label;

  /// Current value, shown in the row and on the thumb while dragging.
  final String? valueLabel;

  /// One line, for the readers' quick settings.
  final bool compact;

  final double value;
  final double min;
  final double max;
  final int? divisions;

  /// Explanatory text below the slider.
  final String? helperText;

  /// Widget after the slider track (e.g. a follow-system button).
  final Widget? trailing;

  final ValueChanged<double> onChanged;
  final ValueChanged<double>? onChangeEnd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final slider = MergeSemantics(
      child: Semantics(
        label: label,
        child: Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          label: valueLabel,
          onChanged: (newValue) {
            AppHaptics.light();
            onChanged(newValue);
          },
          onChangeEnd: onChangeEnd,
        ),
      ),
    );

    return IconTheme.merge(
      // A ListTile's icon colour.
      data: IconThemeData(color: theme.colorScheme.onSurfaceVariant),
      child: Padding(
        padding: _tileInset,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!compact)
              Row(
                children: [
                  if (icon != null) ...[Icon(icon), const SizedBox(width: 16)],
                  Expanded(child: Text(label)),
                  if (valueLabel != null) ...[
                    const SizedBox(width: 16),
                    Text(valueLabel!),
                  ],
                ],
              ),
            Row(
              children: [
                if (compact && icon != null)
                  Tooltip(
                    message: label,
                    excludeFromSemantics: true,
                    child: Icon(icon),
                  ),
                Expanded(child: slider),
                if (compact && valueLabel != null)
                  ExcludeSemantics(child: Text(valueLabel!)),
                ?trailing,
              ],
            ),
            if (helperText != null)
              Text(
                helperText!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A full-width segmented control with an optional label above, inset like a
/// [ListTile]. Fires a medium haptic per selection.
///
/// Segments are words without icons: a third of a phone's width has no room
/// for both in every language.
class SettingsSegmentedRow<T> extends StatelessWidget {
  const SettingsSegmentedRow({
    super.key,
    this.label,
    required this.segments,
    required this.selected,
    required this.onSelected,
  });

  final String? label;
  final List<ButtonSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    assert(
      segments.every((segment) => segment.icon == null),
      'A segment has no room for an icon beside its label',
    );
    final theme = Theme.of(context);
    return Padding(
      padding: _tileInset,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(label!, style: theme.textTheme.titleMedium),
            ),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<T>(
              segments: segments,
              selected: {selected},
              showSelectedIcon: false,
              onSelectionChanged: (selection) {
                AppHaptics.medium();
                onSelected(selection.first);
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// A [SwitchListTile] that fires a medium haptic on toggle. Pass a null
/// [onChanged] to render it disabled.
class SettingsSwitchRow extends StatelessWidget {
  const SettingsSwitchRow({
    super.key,
    this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    this.onChanged,
    this.info,
  });

  final IconData? icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  /// When set, an info button after the title explains the setting.
  final String? info;

  @override
  Widget build(BuildContext context) {
    final callback = onChanged;
    return SwitchListTile(
      secondary: icon != null ? Icon(icon) : null,
      title: SettingTitle(title, info: info),
      subtitle: subtitle != null ? Text(subtitle!) : null,
      value: value,
      onChanged: callback == null
          ? null
          : (newValue) {
              AppHaptics.medium();
              callback(newValue);
            },
    );
  }
}

/// Shows a modal bottom sheet listing one tappable row per value, with a
/// check mark on the selected one. Tapping a row fires a medium haptic,
/// applies [onSelected], and closes the sheet. A row [enabledOf] turns off
/// can't be tapped.
Future<void> showSettingsOptionPickerSheet<T>({
  required BuildContext context,
  required String title,
  String? subtitle,
  required List<T> values,
  T? selected,
  required String Function(T value) labelOf,
  String? Function(T value)? subtitleOf,
  IconData Function(T value)? iconOf,
  bool Function(T value)? enabledOf,
  required ValueChanged<T> onSelected,
}) {
  return showAppSheet(
    context: context,
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final value in values)
                  ListTile(
                    enabled: enabledOf?.call(value) ?? true,
                    leading: iconOf != null ? Icon(iconOf(value)) : null,
                    title: Text(labelOf(value)),
                    subtitle: switch (subtitleOf?.call(value)) {
                      final String text => Text(
                        text,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      null => null,
                    },
                    trailing: value == selected
                        ? Icon(Icons.check, color: theme.colorScheme.primary)
                        : null,
                    onTap: () {
                      AppHaptics.medium();
                      onSelected(value);
                      Navigator.of(sheetContext).pop();
                    },
                  ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

/// A setting's [title], with an info button after it when [info] is set, or
/// below it when the title fills the line: a large font moves the button,
/// never shrinks either. The button shows [info] under the title, so the
/// setting can say exactly what it does. It keeps the colour of an enabled
/// row's icons in a disabled row: a setting that cannot be changed yet (Pro)
/// still explains itself.
///
/// Screen readers get [info] as an action of the row instead of the button:
/// a switch row merges its children into one node, where the button's own
/// tap would be lost.
class SettingTitle extends StatelessWidget {
  const SettingTitle(this.title, {super.key, this.info});

  final String title;
  final String? info;

  @override
  Widget build(BuildContext context) {
    final body = info;
    if (body == null) return Text(title);
    final l10n = context.l10n;
    void show() => showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(child: Text(body)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.commonGotIt),
          ),
        ],
      ),
    );
    return Semantics(
      customSemanticsActions: {
        CustomSemanticsAction(label: l10n.settingsInfoTooltip): show,
      },
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(title),
          ExcludeSemantics(
            child: IconButton(
              icon: const Icon(Icons.info_outline),
              iconSize: 20,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              visualDensity: VisualDensity.compact,
              tooltip: l10n.settingsInfoTooltip,
              onPressed: show,
            ),
          ),
        ],
      ),
    );
  }
}
