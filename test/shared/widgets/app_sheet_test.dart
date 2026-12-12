import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/shared/widgets/app_sheet.dart';

import '../navigation_bar_view.dart';

void main() {
  testWidgets('a sheet ends its content above a 3-button navigation bar and '
      'reaches the edge of the screen behind it', (tester) async {
    drawUnderNavigationBar(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showAppSheet<void>(
              context: context,
              builder: (_) => const SizedBox(key: Key('content'), height: 100),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expectAboveNavigationBar(tester, find.byKey(const Key('content')));
    expect(
      tester.getRect(find.byType(BottomSheet)).bottom,
      tester.view.physicalSize.height,
    );
  });
}
