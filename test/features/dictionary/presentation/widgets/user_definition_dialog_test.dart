import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/features/dictionary/presentation/widgets/user_definition_dialog.dart';

import '../../../../shared/dialog_room.dart';
import '../../../../shared/use_phone.dart';
import '../../../../test_app.dart';

/// The window for a definition of one's own.
void main() {
  for (final (:size, :text) in dialogPhones) {
    testWidgets('on $size with text $text the field being typed in is in '
        'view', (tester) async {
      usePhone(tester, size: size, text: text);
      await tester.pumpWidget(
        ProviderScope(
          child: buildLocalizedTestApp(
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () => showUserDefinitionDialog(context, term: '猫'),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      // The keyboard comes with the window.
      await settleWithKeyboard(tester);
      final definition = find.byType(TextField).last;
      expectCursorInView(tester, definition);

      for (final i in [0, 1]) {
        await typeInView(tester, find.byType(TextField).at(i), 'ねこ');
      }
      for (final typed in ['a cat', 'line\n' * 12]) {
        await tester.showKeyboard(definition);
        await settleWithKeyboard(tester);
        await tester.enterText(definition, typed);
        await settleWithKeyboard(tester);
        expectCursorInView(tester, definition);
      }
      // Two buttons leave enough room for it, but not with large text.
      if (text == 1) expect(find.text('Save').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
