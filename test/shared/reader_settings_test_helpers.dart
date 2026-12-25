import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/features/manga/presentation/providers/pro_access_provider.dart';
import 'package:mekuru/features/reader/data/models/reader_brightness_state.dart';
import 'package:mekuru/features/reader/presentation/providers/reader_providers.dart';
import 'package:mekuru/features/reader/presentation/widgets/reader_settings/reader_settings_sheet_scaffold.dart';
import 'package:mekuru/features/settings/data/models/setting_id.dart';
import 'package:mekuru/features/settings/presentation/widgets/setting_anchor.dart';
import 'package:mekuru/shared/widgets/settings/settings_rows.dart';
// ignore: depend_on_referenced_packages
import 'package:wakelock_plus_platform_interface/wakelock_plus_platform_interface.dart';

/// A wakelock that is never on and never touches the platform channel.
class NoWakelock extends WakelockPlusPlatformInterface {
  @override
  bool get isMock => true;

  @override
  Future<bool> get enabled async => false;

  @override
  Future<void> toggle({required bool enable}) async {}
}

/// Brightness notifier fake that never touches the platform channel.
class FakeReaderBrightnessNotifier extends ReaderBrightnessNotifier {
  @override
  ReaderBrightnessState build() => const ReaderBrightnessState();

  @override
  Future<void> applyForReaderOpen() async {}

  @override
  Future<void> resetBrightness() async {}
}

/// Pro-unlock notifier fake with a fixed unlock state.
class FakeProUnlockedNotifier extends ProUnlockedNotifier {
  FakeProUnlockedNotifier(this._unlocked);
  final bool _unlocked;

  @override
  Future<bool> build() async => _unlocked;
}

/// Settings surfaces build rows lazily inside scrollables; scroll until
/// [finder] is built and visible before interacting with it.
Future<void> scrollSettingsTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    100,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

/// The rows of one box of a quick settings sheet, by the names people see.
Set<String> scopeBoxRows(WidgetTester tester, String box) => {
  for (final row
      in find
          .descendant(
            of: find.ancestor(
              of: find.text(box),
              matching: find.byType(SettingsScopeBox),
            ),
            matching: find.byWidgetPredicate((_) => true),
          )
          .evaluate())
    ?settingRowTitle(row.widget),
};

/// The name of the setting whose row [widget] is; null for any other widget.
String? settingRowTitle(Widget widget) => switch (widget) {
  SettingsSliderRow(:final label) => label,
  SettingsSegmentedRow(:final label?) => label,
  SettingsSegmentedRow(:final segments) =>
    segments.map((s) => (s.label! as Text).data).join(' | '),
  // A switch row is built from a ListTile, so it counts here too.
  ListTile(title: Text(:final data?)) => data,
  ListTile(title: SettingTitle(:final title)) => title,
  _ => null,
};

/// The settings whose rows a page's list holds, in order, those too far down
/// to be built included.
List<SettingId> settingsInList(WidgetTester tester) => [
  for (final child
      in (tester.widget<ListView>(find.byType(ListView)).childrenDelegate
              as SliverChildListDelegate)
          .children)
    if (child is SettingAnchor) child.id,
];

/// Shows a whole settings page or sheet at once.
void useTallView(WidgetTester tester, {double height = 3000}) {
  tester.view
    ..physicalSize = Size(800, height)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
