import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/shared/utils/text_insert.dart';

void main() {
  test('goes in at the cursor, which moves after it', () {
    final controller = TextEditingController(text: '日語')
      ..selection = const TextSelection.collapsed(offset: 1);
    insertAtCursor(controller, '本');
    expect(controller.text, '日本語');
    expect(controller.selection, const TextSelection.collapsed(offset: 2));
  });

  test('replaces the selected text', () {
    final controller = TextEditingController(text: '食べる')
      ..selection = const TextSelection(baseOffset: 0, extentOffset: 3);
    insertAtCursor(controller, '話');
    expect(controller.text, '話');
    expect(controller.selection, const TextSelection.collapsed(offset: 1));
  });

  test('goes at the end of a field that never had a cursor', () {
    final controller = TextEditingController(text: '日本');
    insertAtCursor(controller, '語');
    expect(controller.text, '日本語');
    expect(controller.selection, const TextSelection.collapsed(offset: 3));
  });
}
