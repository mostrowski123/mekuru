import 'package:material_ui/material_ui.dart';

/// Where an iPad share sheet points: [context]'s widget, clipped to the
/// screen. On iPad the sheet is a popover, and share_plus refuses to share
/// without that rect on screen. Android ignores it.
Rect? shareOriginOf(BuildContext context) {
  final box = context.findRenderObject() as RenderBox?;
  return box == null
      ? null
      : (box.localToGlobal(Offset.zero) & box.size).intersect(
          Offset.zero & MediaQuery.sizeOf(context),
        );
}
