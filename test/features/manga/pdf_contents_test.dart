import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/features/manga/data/services/pdf_contents.dart';
import 'package:pdfrx/pdfrx.dart';

PdfOutlineNode _node(
  String title, {
  int? page,
  List<PdfOutlineNode> children = const [],
}) => PdfOutlineNode(
  title: title,
  dest: page == null ? null : PdfDest(page, PdfDestCommand.fit, null),
  children: children,
);

List<(String, int, int)> _contents(List<PdfOutlineNode> outline) => [
  for (final entry in pdfContents(outline, pageCount: 10))
    (entry.title, entry.pageIndex, entry.depth),
];

void main() {
  test('chapters come in reading order with their page and depth', () {
    expect(
      _contents([
        _node('第一章', page: 1, children: [_node('一', page: 2)]),
        _node('第二章', page: 5),
      ]),
      [('第一章', 0, 0), ('一', 1, 1), ('第二章', 4, 0)],
    );
  });

  test('a heading that points nowhere opens at its first chapter', () {
    expect(
      _contents([
        _node('上巻', children: [_node('序'), _node('第一章', page: 3)]),
      ]),
      [('上巻', 2, 0), ('第一章', 2, 1)],
    );
  });

  test('an entry with no title is skipped and its chapters move up', () {
    expect(
      _contents([
        _node(' ', page: 1, children: [_node('第一章', page: 2)]),
      ]),
      [('第一章', 1, 0)],
    );
  });

  test('an entry that opens no page of this PDF is left out', () {
    expect(_contents([_node('a', page: 0), _node('b', page: 11)]), isEmpty);
    expect(_contents(const []), isEmpty);
  });

  test('line breaks inside a title become spaces', () {
    expect(_contents([_node('Part 1\r\n Intro\t', page: 1)]), [
      ('Part 1 Intro', 0, 0),
    ]);
  });
}
