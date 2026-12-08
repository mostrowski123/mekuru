import 'package:flutter/widgets.dart';

/// Puts [text] at the cursor in [controller], replacing any selected text,
/// and leaves the cursor after it. A field that never had a cursor gets the
/// text at its end.
void insertAtCursor(TextEditingController controller, String text) {
  final value = controller.value;
  final range = value.selection.isValid
      ? value.selection
      : TextSelection.collapsed(offset: value.text.length);
  controller.value = TextEditingValue(
    text: value.text.replaceRange(range.start, range.end, text),
    selection: TextSelection.collapsed(offset: range.start + text.length),
  );
}
