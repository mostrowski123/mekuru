import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/features/manga/data/services/pdf_pages.dart';

void main() {
  test('an A4 page is as sharp as an 11-inch iPad shows it, either way up', () {
    Size image(double width, double height) =>
        Size(width, height) * PdfPages.renderScale(width, height);

    // The screen is 1668 x 2388 pixels (MEKURU-3G). A landscape page is often
    // two scanned as one: it needs as many pixels, not the same width.
    expect(image(595, 842).width, greaterThanOrEqualTo(1668));
    expect(image(842, 595).height, greaterThanOrEqualTo(1668));
  });
}
