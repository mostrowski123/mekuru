import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mekuru/features/settings/data/models/setting_id.dart';

/// Shows where on a page the setting [id] is, which a search result led to:
/// its [SettingAnchor] scrolls into view and is tinted for a moment. The page
/// keeps the time, because a row can be built anew at any point (a progress
/// bar comes in above it), and the moment must not come with it.
class SettingHighlight extends StatefulWidget {
  const SettingHighlight({super.key, required this.id, required this.child});

  /// Null shows nothing.
  final SettingId? id;
  final Widget child;

  /// For the page's list. It builds its rows as they come near the screen,
  /// and one that isn't built can't be scrolled to, so with a row to show it
  /// builds them all.
  static ScrollCacheExtent? cacheExtentOf(BuildContext context) =>
      _Shown.of(context) == null ? null : const ScrollCacheExtent.viewport(100);

  @override
  State<SettingHighlight> createState() => _SettingHighlightState();
}

class _SettingHighlightState extends State<SettingHighlight> {
  SettingId? _shown;
  Timer? _end;

  @override
  void initState() {
    super.initState();
    _show();
  }

  @override
  void didUpdateWidget(SettingHighlight oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.id != oldWidget.id) _show();
  }

  void _show() {
    _end?.cancel();
    _shown = widget.id;
    if (_shown == null) return;
    _end = Timer(
      const Duration(milliseconds: 1500),
      () => setState(() => _shown = null),
    );
  }

  @override
  void dispose() {
    _end?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Shown(id: _shown, child: widget.child);
}

/// The row to show now.
class _Shown extends InheritedWidget {
  const _Shown({required this.id, required super.child});

  final SettingId? id;

  static SettingId? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Shown>()?.id;

  @override
  bool updateShouldNotify(_Shown oldWidget) => id != oldWidget.id;
}

/// The row of the setting [id], for [SettingHighlight] to show.
class SettingAnchor extends StatefulWidget {
  const SettingAnchor(this.id, {super.key, required this.child});

  final SettingId id;
  final Widget child;

  @override
  State<SettingAnchor> createState() => _SettingAnchorState();
}

class _SettingAnchorState extends State<SettingAnchor> {
  var _shown = false;

  /// Whether the row has its tint, seen or faded. It keeps it: taking it off
  /// would build the row anew.
  var _tinted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update();
  }

  @override
  void didUpdateWidget(SettingAnchor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.id == oldWidget.id) return;
    _tinted = false;
    _update();
  }

  void _update() {
    final shown = _Shown.of(context) == widget.id;
    if (shown && !_shown) {
      WidgetsBinding.instance.addPostFrameCallback(_keepInView);
    }
    _shown = shown;
    _tinted |= shown;
  }

  /// Scrolls to the row, and again after each frame while it is shown: what
  /// loads late above it pushes it away. Until the user scrolls.
  void _keepInView(Duration _) {
    if (!mounted || !_shown) return;
    if (Scrollable.of(context).position.isScrollingNotifier.value) return;
    unawaited(Scrollable.ensureVisible(context, alignment: 0.2));
    WidgetsBinding.instance.addPostFrameCallback(_keepInView);
  }

  @override
  Widget build(BuildContext context) {
    if (!_tinted) return widget.child;
    final color = Theme.of(context).colorScheme.primaryContainer;
    return TweenAnimationBuilder(
      // From the full tint at once, then fading.
      tween: Tween<double>(end: _shown ? 1 : 0),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 500),
      builder: (_, alpha, child) => ColoredBox(
        color: color.withValues(alpha: alpha),
        child: child,
      ),
      // Its own Material, or a ListTile's ink would be drawn behind the tint.
      child: Material(type: MaterialType.transparency, child: widget.child),
    );
  }
}
