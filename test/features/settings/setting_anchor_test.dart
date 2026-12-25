import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/features/settings/data/models/setting_id.dart';
import 'package:mekuru/features/settings/presentation/widgets/setting_anchor.dart';

void main() {
  /// A page whose row at 1,000 is the one to show. What this returns puts a
  /// row of 700 above it, as a list that loads or starts a job does. With
  /// the anchors next to each other that hands the state of one to the next;
  /// [apart], it builds them anew.
  Future<void Function()> pumpList(
    WidgetTester tester, {
    bool disableAnimations = false,
    bool apart = false,
  }) async {
    final loaded = ValueNotifier(false);
    addTearDown(loaded.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: disableAnimations),
          child: Material(
            child: SettingHighlight(
              id: SettingId.furigana,
              child: ValueListenableBuilder(
                valueListenable: loaded,
                builder: (context, loaded, _) => ListView(
                  scrollCacheExtent: SettingHighlight.cacheExtentOf(context),
                  children: [
                    const SizedBox(height: 1000),
                    if (loaded)
                      const SettingAnchor(
                        SettingId.fontSize,
                        child: SizedBox(height: 700),
                      ),
                    const SettingAnchor(
                      SettingId.furigana,
                      child: ListTile(title: Text('Furigana')),
                    ),
                    if (apart) const Divider(),
                    const SettingAnchor(
                      SettingId.font,
                      child: ListTile(title: Text('Font')),
                    ),
                    const SizedBox(height: 2000),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    return () => loaded.value = true;
  }

  double top(WidgetTester tester) =>
      tester.getTopLeft(find.text('Furigana', skipOffstage: false)).dy;

  double tintOf(WidgetTester tester, String row) {
    final tint = find.ancestor(
      of: find.text(row),
      matching: find.descendant(
        of: find.byType(SettingAnchor),
        matching: find.byType(ColoredBox),
      ),
    );
    return tint.evaluate().isEmpty
        ? 0
        : tester.widget<ColoredBox>(tint.first).color.a;
  }

  testWidgets('the row a search led to is in view and tinted, and no other', (
    tester,
  ) async {
    await pumpList(tester);
    expect(top(tester), inInclusiveRange(0, 300));
    expect(tintOf(tester, 'Furigana'), 1);
    expect(tintOf(tester, 'Font'), 0);

    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pump(const Duration(milliseconds: 250));
    expect(tintOf(tester, 'Furigana'), inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
    expect(tintOf(tester, 'Furigana'), 0);
  });

  for (final apart in [false, true]) {
    final rows = apart ? 'rows apart' : 'rows next to each other';

    testWidgets('it stays in view and tinted when a row comes in above it: '
        '$rows', (tester) async {
      final load = await pumpList(tester, apart: apart);
      await tester.pump(const Duration(milliseconds: 500));
      load();
      await tester.pump();
      await tester.pump();
      expect(top(tester), inInclusiveRange(0, 300));
      expect(tintOf(tester, 'Furigana'), 1);
      expect(tintOf(tester, 'Font'), 0);
    });

    testWidgets('the moment does not come again when the page changes later: '
        '$rows', (tester) async {
      final load = await pumpList(tester, apart: apart);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      await tester.timedDrag(
        find.byType(ListView),
        const Offset(0, 500),
        const Duration(milliseconds: 300),
      );
      await tester.pumpAndSettle();
      final offset = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position
          .pixels;

      load();
      await tester.pumpAndSettle();
      expect(
        tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels,
        offset,
      );
      expect(
        find.descendant(
          of: find.byType(SettingAnchor, skipOffstage: false),
          matching: find.byWidgetPredicate(
            (widget) => widget is ColoredBox && widget.color.a > 0,
            skipOffstage: false,
          ),
        ),
        findsNothing,
      );
    });
  }

  testWidgets('it does not hold on to a list the user scrolls', (tester) async {
    await pumpList(tester);
    final before = top(tester);
    await tester.timedDrag(
      find.byType(ListView),
      const Offset(0, 250),
      const Duration(milliseconds: 300),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(top(tester), greaterThan(before + 150));
  });

  testWidgets('with animations off the tint goes at once', (tester) async {
    await pumpList(tester, disableAnimations: true);
    expect(tintOf(tester, 'Furigana'), 1);
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pump();
    expect(tintOf(tester, 'Furigana'), 0);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
