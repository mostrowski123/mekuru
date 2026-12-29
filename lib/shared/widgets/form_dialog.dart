import 'package:material_ui/material_ui.dart';

/// A dialog with fields to type in, which keeps the one being typed in in view
/// above the keyboard, also on a small phone, with large text and after the
/// phone was turned: title, form and, where they would leave no room, the
/// buttons scroll together. Whoever scrolls away from it stays there.
///
/// Each field takes [scrollPadding]. What a button has to say can be out of
/// view, so whoever says it calls [closeKeyboard] first and then
/// [bringIntoView].
class FormDialog extends StatefulWidget {
  const FormDialog({
    super.key,
    required this.title,
    required this.form,
    required this.buttons,
  });

  final Widget title;
  final Widget form;
  final List<Widget> buttons;

  /// What the dialog's margins and a field take above the keyboard, and what
  /// each button does when they stand one above the other, as on a small phone:
  /// with text of the usual size.
  static const _roomForField = 208.0;
  static const _roomForButton = 48.0;

  /// For [TextField.scrollPadding]: a field that is scrolled to by its cursor
  /// shows its label too, with large text as well.
  static const scrollPadding = EdgeInsets.symmetric(vertical: 48);

  /// Makes room for an answer.
  static void closeKeyboard() => FocusManager.instance.primaryFocus?.unfocus();

  /// Scrolls to what has [key], once it is laid out.
  static void bringIntoView(GlobalKey key) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (key.currentContext case final shown?) {
          Scrollable.ensureVisible(shown);
        }
      });

  @override
  State<FormDialog> createState() => _FormDialogState();
}

class _FormDialogState extends State<FormDialog> {
  Size? _screen;

  /// The size of the screen, of its text or of the keyboard changed. A field
  /// follows its keyboard by itself, but only as that grows, and not when the
  /// phone is turned.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final screen = MediaQuery.sizeOf(context);
    final isTurned = screen != _screen;
    _screen = screen;
    // Out of view before that is laid out, somebody has scrolled away from it,
    // by hand or with a screen reader.
    if (!isTurned && !_isCursorInView) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _bringCursorIntoView());
  }

  /// The field that is typed in, when it has a cursor.
  EditableTextState? get _typedIn {
    final field = FocusScope.of(
      context,
      createDependency: false,
    ).focusedChild?.context?.findAncestorStateOfType<EditableTextState>();
    return field != null && field.textEditingValue.selection.isValid
        ? field
        : null;
  }

  /// Whether some of the cursor is in what its field shows, which can have more
  /// lines, and in what the dialog shows. Also when that is nothing, as while
  /// the keyboard of an upright phone is there on its side.
  bool get _isCursorInView {
    final field = _typedIn;
    if (field == null) return false;
    final text = field.renderEditable;
    final dialog = field.context
        .findAncestorStateOfType<ScrollableState>()
        ?.context
        .findRenderObject();
    for (final shown in [text, ?dialog as RenderBox?]) {
      final cursor = MatrixUtils.transformRect(
        text.getTransformTo(shown),
        text.getLocalRectForCaret(field.textEditingValue.selection.extent),
      );
      if (shown.size.height > 0 &&
          (cursor.bottom <= 0 || cursor.top >= shown.size.height)) {
        return false;
      }
    }
    return true;
  }

  void _bringCursorIntoView() {
    if (!mounted) return;
    final field = _typedIn;
    if (field == null) return;
    final cursor = field.textEditingValue.selection.extent;
    // In a field of several lines first, then the field in the dialog.
    field.bringIntoView(cursor);
    final text = field.renderEditable;
    text.showOnScreen(
      rect: FormDialog.scrollPadding.inflateRect(
        text.getLocalRectForCaret(cursor),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final FormDialog(:title, :form, :buttons) = widget;
    // From usual text, as AlertDialog has it: the larger a text, the less a
    // phone may enlarge it.
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final hasRoomForButtons =
        MediaQuery.sizeOf(context).height -
            MediaQuery.viewInsetsOf(context).bottom >=
        (FormDialog._roomForField +
                buttons.length * FormDialog._roomForButton) *
            textScale;
    return Padding(
      // By itself the dialog follows the keyboard with a delay, and what is
      // typed in has been scrolled into view by then.
      padding: MediaQuery.viewInsetsOf(context),
      child: MediaQuery.removeViewInsets(
        context: context,
        removeBottom: true,
        child: AlertDialog(
          scrollable: true,
          title: title,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Always the first of these: it would lose what is typed in.
              form,
              if (!hasRoomForButtons) ...[
                const SizedBox(height: 24),
                OverflowBar(
                  alignment: MainAxisAlignment.end,
                  spacing: 8,
                  overflowAlignment: OverflowBarAlignment.end,
                  children: buttons,
                ),
              ],
            ],
          ),
          actions: hasRoomForButtons ? buttons : null,
        ),
      ),
    );
  }
}

/// A field with its label above it, which takes the lines it needs there: a
/// field's own has one, and is cut off on a small phone or with large text.
class LabelledField extends StatefulWidget {
  const LabelledField({super.key, required this.label, required this.field});

  final String label;

  /// The field, which takes the focus node.
  final TextField Function(FocusNode focus) field;

  @override
  State<LabelledField> createState() => _LabelledFieldState();
}

class _LabelledFieldState extends State<LabelledField> {
  final _focus = FocusNode();

  /// Also opens the keyboard again when somebody has put it away.
  void _type() => _focus.context
      ?.findAncestorStateOfType<EditableTextState>()
      ?.requestKeyboard();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        // A screen reader has it with the field.
        ExcludeSemantics(
          child: GestureDetector(
            onTap: _type,
            child: Text(
              widget.label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
        Semantics(label: widget.label, child: widget.field(_focus)),
      ],
    );
  }
}
