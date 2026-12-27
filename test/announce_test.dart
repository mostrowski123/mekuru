import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/main.dart' show announce, scaffoldMessengerKey;

import 'test_app.dart';

/// Messages over whatever screen is up.
void main() {
  for (final (what, message, seconds) in [
    ('a short one', '猫の本', 4),
    ('one of two lines', 'Added "猫の本" to your library. ' * 3, 6),
    (
      'a sentence in Japanese, which says as much with half the characters',
      '猫の本を本棚に追加しました。' * 3,
      5,
    ),
    ('a long one', 'The download failed, as your server is not there. ' * 10, 10),
  ]) {
    testWidgets('$what is there for about $seconds seconds', (tester) async {
      await tester.pumpWidget(
        buildLocalizedTestApp(
          home: const Scaffold(),
          scaffoldMessengerKey: scaffoldMessengerKey,
        ),
      );
      announce((_) => message);
      await tester.pump();

      const step = Duration(milliseconds: 100);
      var there = Duration.zero;
      while (find.text(message).evaluate().isNotEmpty) {
        await tester.pump(step);
        there += step;
      }
      // With the moment it takes to come and go.
      expect(there.inMilliseconds / 1000, closeTo(seconds + 0.5, 0.5));
    });
  }
}
