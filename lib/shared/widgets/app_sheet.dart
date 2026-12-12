import 'package:material_ui/material_ui.dart';

/// Opens [builder] in a modal bottom sheet. Every sheet in the app opens here.
///
/// A sheet reaches the bottom edge of the screen, under Android's navigation
/// bar and the iPhone's home indicator. Its colour runs on to that edge and
/// its content ends above the bar, so [builder] adds no inset of its own: the
/// padding it reads from MediaQuery is already zero. A sheet with a look of
/// its own sets [backgroundColor] and [shape], which reach the edge, instead
/// of painting a background inside [builder].
///
/// [useSafeArea] is Flutter's, and keeps a tall sheet below the status bar.
Future<T?> showAppSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = false,
  bool useSafeArea = false,
  bool? showDragHandle,
  Color? backgroundColor,
  ShapeBorder? shape,
  Color? barrierColor,
  AnimationStyle? sheetAnimationStyle,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: isScrollControlled,
  useSafeArea: useSafeArea,
  showDragHandle: showDragHandle,
  backgroundColor: backgroundColor,
  shape: shape,
  barrierColor: barrierColor,
  sheetAnimationStyle: sheetAnimationStyle,
  builder: (_) => SafeArea(top: false, child: Builder(builder: builder)),
);
