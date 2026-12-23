import 'package:mekuru/features/manga/data/models/mokuro_models.dart';
import 'package:pdfrx/pdfrx.dart' show PdfOutlineNode;

final _whitespace = RegExp(r'\s+');

/// A PDF's outline as the manga reader's table of contents, in reading order.
/// A heading that points nowhere itself opens where its first chapter does,
/// and an entry with no title or no page is left out, its chapters kept.
List<MangaContentsEntry> pdfContents(
  List<PdfOutlineNode> outline, {
  required int pageCount,
}) {
  final entries = <MangaContentsEntry>[];

  void add(List<PdfOutlineNode> nodes, int depth) {
    for (final node in nodes) {
      final title = node.title.replaceAll(_whitespace, ' ').trim();
      final page = _pageOf(node, pageCount);
      final listed = title.isNotEmpty && page != null;
      if (listed) {
        entries.add(
          MangaContentsEntry(title: title, pageIndex: page, depth: depth),
        );
      }
      add(node.children, listed ? depth + 1 : depth);
    }
  }

  add(outline, 0);
  return entries;
}

/// The 0-based page [node] opens at: its own, else its first descendant's.
int? _pageOf(PdfOutlineNode node, int pageCount) {
  final page = node.dest?.pageNumber;
  if (page != null && page >= 1 && page <= pageCount) return page - 1;
  for (final child in node.children) {
    final childPage = _pageOf(child, pageCount);
    if (childPage != null) return childPage;
  }
  return null;
}
