import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:pdfrx/pdfrx.dart' show Pdfrx;

/// What a page of [buildPdf] holds.
sealed class PdfTestPage {
  const PdfTestPage();
}

/// A page of black bars drawn as shapes, as sharp as text at any size: from a
/// tenth to nine tenths of the page's width, and from its top third down.
class DrawnPage extends PdfTestPage {
  const DrawnPage();
}

/// A page that is one black and white picture of [width] x [height] pixels,
/// its left half black, as a scan fills its page. [inForm] wraps it in a form
/// that places it, as some scanners do.
class ScannedPage extends PdfTestPage {
  const ScannedPage(this.width, this.height, {this.inForm = false});

  final int width;
  final int height;
  final bool inForm;
}

/// Points PDFium at the library that `flutter test` built for this machine.
/// Left to itself it looks for the one `dart run` leaves in .dart_tool, here
/// or in a folder above: a machine that has one passes, and CI, which has
/// none, fails.
void _useBuiltPdfium() {
  final manifest = File(
    'build/native_assets/${Platform.operatingSystem}/native_assets.json',
  );
  final assets =
      jsonDecode(manifest.readAsStringSync())['native-assets'] as Map;
  final [_, path] =
      (assets.values.single as Map)['package:pdfium_dart/libpdfium'] as List;
  Pdfrx.pdfiumModulePath = path as String;
}

/// The bytes of a PDF of A4 pages, for PDFium to read in this test.
Uint8List buildPdf(List<PdfTestPage> pages) {
  _useBuiltPdfium();
  const w = 595;
  const h = 842;
  final objects = <List<int>>[]; // object n is objects[n - 1]
  int add(String dict, [List<int>? stream]) {
    objects.add([
      ...latin1.encode(dict),
      if (stream != null) ...[
        ...latin1.encode('\nstream\n'),
        ...stream,
        ...latin1.encode('\nendstream'),
      ],
    ]);
    return objects.length;
  }

  // 1 is the catalogue and 2 the page tree, filled in below.
  add('');
  add('');
  final kids = <int>[];
  for (final page in pages) {
    final String content;
    var resources = '';
    switch (page) {
      case DrawnPage():
        content = [
          for (var y = 100; y < h * 2 / 3; y += 24)
            '${w / 10} $y ${w * 8 / 10} 9 re f',
        ].join('\n');
      case ScannedPage(:final width, :final height, :final inForm):
        final row = (width + 7) ~/ 8;
        // 1 is white: ones from the middle of each row on.
        final bits = Uint8List(row * height);
        for (var y = 0; y < height; y++) {
          bits.fillRange(y * row + row ~/ 2, (y + 1) * row, 0xFF);
        }
        final packed = zlib.encode(bits);
        var picture = add(
          '<< /Type /XObject /Subtype /Image /Width $width /Height $height '
          '/ColorSpace /DeviceGray /BitsPerComponent 1 /Filter /FlateDecode '
          '/Length ${packed.length} >>',
          packed,
        );
        if (inForm) {
          const draw = '/P Do';
          picture = add(
            '<< /Type /XObject /Subtype /Form /BBox [0 0 1 1] '
            '/Matrix [$w 0 0 $h 0 0] /Resources << /XObject << /P $picture 0 R '
            '>> >> /Length ${draw.length} >>',
            latin1.encode(draw),
          );
        }
        resources = '/XObject << /P $picture 0 R >>';
        content = inForm ? '/P Do' : '$w 0 0 $h 0 0 cm /P Do';
    }
    final stream = add(
      '<< /Length ${content.length} >>',
      latin1.encode(content),
    );
    kids.add(
      add(
        '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 $w $h] '
        '/Resources << $resources >> /Contents $stream 0 R >>',
      ),
    );
  }
  objects[0] = latin1.encode('<< /Type /Catalog /Pages 2 0 R >>');
  objects[1] = latin1.encode(
    '<< /Type /Pages /Count ${kids.length} '
    '/Kids [${kids.map((kid) => '$kid 0 R').join(' ')}] >>',
  );

  final out = BytesBuilder()..add(latin1.encode('%PDF-1.4\n'));
  final offsets = <int>[];
  for (final (i, object) in objects.indexed) {
    offsets.add(out.length);
    out
      ..add(latin1.encode('${i + 1} 0 obj\n'))
      ..add(object)
      ..add(latin1.encode('\nendobj\n'));
  }
  final table = out.length;
  out.add(
    latin1.encode(
      'xref\n0 ${objects.length + 1}\n0000000000 65535 f \n'
      '${offsets.map((o) => '${'$o'.padLeft(10, '0')} 00000 n \n').join()}'
      'trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\n'
      'startxref\n$table\n%%EOF\n',
    ),
  );
  return out.takeBytes();
}
