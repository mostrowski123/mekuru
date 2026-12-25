import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/shared/widgets/settings/settings_rows.dart';

import '../../test_app.dart';

Widget _wrap(Widget child) {
  return MaterialApp(home: Scaffold(body: child));
}

void main() {
  group('SettingsSectionHeader', () {
    testWidgets('renders its title', (tester) async {
      await tester.pumpWidget(
        _wrap(const SettingsSectionHeader(title: 'EPUB')),
      );
      expect(find.text('EPUB'), findsOneWidget);
    });
  });

  group('SettingsSliderRow', () {
    testWidgets('renders label, value and helper text', (tester) async {
      await tester.pumpWidget(
        _wrap(
          SettingsSliderRow(
            icon: Icons.text_fields,
            label: 'Font size',
            valueLabel: '18',
            value: 18,
            min: 12,
            max: 32,
            helperText: 'Applies to all books',
            onChanged: (_) {},
          ),
        ),
      );
      expect(find.text('Font size'), findsOneWidget);
      expect(find.text('18'), findsOneWidget);
      expect(find.text('Applies to all books'), findsOneWidget);
      expect(find.byIcon(Icons.text_fields), findsOneWidget);
    });

    testWidgets('a long name wraps and leaves the value in view', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(320, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _wrap(
          SettingsSliderRow(
            icon: Icons.manage_search,
            label: 'Tamaño de fuente para búsquedas',
            valueLabel: '16 pt',
            value: 16,
            min: 12,
            max: 32,
            onChanged: (_) {},
          ),
        ),
      );
      // A row that overflows also fails the test by itself.
      expect(tester.getBottomRight(find.text('16 pt')).dx, 320 - 16);
    });

    testWidgets('fires onChanged and onChangeEnd on drag', (tester) async {
      double? changed;
      double? changeEnded;
      await tester.pumpWidget(
        _wrap(
          SettingsSliderRow(
            label: 'Size',
            value: 0.5,
            min: 0,
            max: 1,
            onChanged: (value) => changed = value,
            onChangeEnd: (value) => changeEnded = value,
          ),
        ),
      );
      await tester.drag(find.byType(Slider), const Offset(100, 0));
      expect(changed, isNotNull);
      expect(changeEnded, isNotNull);
    });

    testWidgets('a compact row shows its icon, value and trailing widget, and '
        'reads out its name', (tester) async {
      await tester.pumpWidget(
        _wrap(
          SettingsSliderRow(
            compact: true,
            icon: Icons.brightness_low,
            label: 'Brightness',
            valueLabel: '50%',
            value: 0.5,
            min: 0,
            max: 1,
            trailing: const Icon(Icons.brightness_auto),
            onChanged: (_) {},
          ),
        ),
      );
      expect(find.byIcon(Icons.brightness_low), findsOneWidget);
      expect(find.byIcon(Icons.brightness_auto), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);
      expect(find.text('Brightness'), findsNothing);
      expect(find.semantics.byLabel(RegExp('^Brightness')), findsOne);
    });
  });

  group('SettingsSegmentedRow', () {
    testWidgets('reports the tapped value', (tester) async {
      String? selected;
      await tester.pumpWidget(
        _wrap(
          SettingsSegmentedRow<String>(
            label: 'Direction',
            segments: const [
              ButtonSegment(value: 'rtl', label: Text('Right to left')),
              ButtonSegment(value: 'ltr', label: Text('Left to right')),
            ],
            selected: 'rtl',
            onSelected: (value) => selected = value,
          ),
        ),
      );
      expect(find.text('Direction'), findsOneWidget);
      await tester.tap(find.text('Left to right'));
      expect(selected, 'ltr');
    });
  });

  group('SettingsSwitchRow', () {
    testWidgets('toggles and reports the new value', (tester) async {
      bool? toggled;
      await tester.pumpWidget(
        _wrap(
          SettingsSwitchRow(
            icon: Icons.link_off,
            title: 'Disable links',
            subtitle: 'Tap linked text to look it up',
            value: false,
            onChanged: (value) => toggled = value,
          ),
        ),
      );
      await tester.tap(find.byType(SwitchListTile));
      expect(toggled, isTrue);
    });

    testWidgets('renders disabled when onChanged is null', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SettingsSwitchRow(title: 'Split vertical text', value: false),
        ),
      );
      final tile = tester.widget<SwitchListTile>(find.byType(SwitchListTile));
      expect(tile.onChanged, isNull);
    });
  });

  group('SettingsSwitchRow with info', () {
    Future<List<bool>> pumpRow(WidgetTester tester) async {
      final toggles = <bool>[];
      await tester.pumpWidget(
        buildLocalizedTestApp(
          home: Scaffold(
            body: SettingsSwitchRow(
              title: 'Small kana',
              value: false,
              onChanged: toggles.add,
              info: 'What it changes.',
            ),
          ),
        ),
      );
      return toggles;
    }

    testWidgets('its info button explains the setting', (tester) async {
      final toggles = await pumpRow(tester);

      await tester.tap(find.byTooltip('What does this do?'));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Small kana'),
        ),
        findsOneWidget,
      );
      expect(find.text('What it changes.'), findsOneWidget);
      expect(toggles, isEmpty);

      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();
      expect(find.text('What it changes.'), findsNothing);
    });

    testWidgets('screen readers turn it on with a tap and open the info as '
        'an action of the row', (tester) async {
      final semantics = tester.ensureSemantics();
      final toggles = await pumpRow(tester);
      final row = find.semantics.byLabel(RegExp('Small kana'));

      tester.semantics.customAction(
        row,
        const CustomSemanticsAction(label: 'What does this do?'),
      );
      await tester.pumpAndSettle();
      expect(find.text('What it changes.'), findsOneWidget);
      expect(toggles, isEmpty);

      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();
      tester.semantics.tap(row);
      await tester.pump();
      expect(toggles, [true]);
      semantics.dispose();
    });

    testWidgets('the rest of the row still turns it on', (tester) async {
      final toggles = await pumpRow(tester);

      await tester.tap(find.byType(Switch));
      await tester.pump();

      expect(toggles, [true]);
      expect(find.text('What it changes.'), findsNothing);
    });
  });
}
