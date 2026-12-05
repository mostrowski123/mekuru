import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/shared/theme/app_theme.dart';

/// material_ui dims behind a dialog or modal sheet with the scheme's scrim
/// at 32%; the app keeps the black54 it had on Flutter's own Material
/// library, in both themes.
void main() {
  const seed = Colors.indigo;
  final themes = {
    'light': AppTheme.lightTheme(seed),
    'dark': AppTheme.darkTheme(seed),
    'pure black': AppTheme.darkTheme(seed, pureBlack: true),
  };

  Color? topBarrierColor(WidgetTester tester) =>
      tester.widgetList<ModalBarrier>(find.byType(ModalBarrier)).last.color;

  for (final MapEntry(key: name, value: theme) in themes.entries) {
    testWidgets('a dialog dims the screen with black54 ($name)', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => const AlertDialog(content: Text('x')),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(topBarrierColor(tester), Colors.black54);
    });

    testWidgets('a modal sheet dims the screen with black54 ($name)', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                builder: (_) => const Text('x'),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(topBarrierColor(tester), Colors.black54);
    });
  }
}
