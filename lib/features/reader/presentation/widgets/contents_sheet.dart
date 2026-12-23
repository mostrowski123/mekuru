import 'package:material_ui/material_ui.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/l10n/l10n.dart';
import 'package:mekuru/shared/widgets/app_sheet.dart';

/// One line of a table of contents: [depth] is 0 for a top-level chapter,
/// and [open] shows it in the reader.
typedef ContentsLine = ({String title, int depth, VoidCallback open});

/// A book's table of contents, in reading order. The sheet closes before the
/// tapped line opens. [format] is the reader's, for usage telemetry.
Future<void> showContentsSheet(
  BuildContext context,
  List<ContentsLine> lines, {
  required String format,
}) {
  return showAppSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      builder: (context, scrollController) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              context.l10n.readerTableOfContents,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              itemCount: lines.length,
              itemBuilder: (context, index) {
                final (:title, :depth, :open) = lines[index];
                return ListTile(
                  title: Text('${'  ' * depth}$title'),
                  onTap: () {
                    Navigator.pop(context);
                    logUsage('reader.contents_used', attrs: {'format': format});
                    open();
                  },
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}
