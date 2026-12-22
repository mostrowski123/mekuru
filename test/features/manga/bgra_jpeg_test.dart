import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:mekuru/features/manga/data/services/bgra_jpeg.dart';

/// What the PDF import wrote its pages with before [encodeBgraJpeg]: books
/// imported since must hold the same files.
Uint8List _packageImage(Uint8List bgra, int width, int height, int quality) =>
    img.encodeJpg(
      img.Image.fromBytes(
        width: width,
        height: height,
        bytes: Uint8List.fromList(bgra).buffer,
        numChannels: 4,
        order: img.ChannelOrder.bgra,
      ),
      quality: quality,
    );

/// [width] x [height] pixels, each the blue, green, red and alpha that
/// [paint] gives for its place.
Uint8List _picture(
  int width,
  int height,
  (int, int, int, int) Function(int x, int y) paint,
) {
  final bgra = Uint8List(width * height * 4);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final (b, g, r, a) = paint(x, y);
      bgra.setRange((y * width + x) * 4, (y * width + x) * 4 + 4, [b, g, r, a]);
    }
  }
  return bgra;
}

void _expectSameFile(Uint8List bgra, int width, int height, int quality) {
  final expected = _packageImage(bgra, width, height, quality);
  final actual = encodeBgraJpeg(
    Uint8List.fromList(bgra),
    width,
    height,
    quality: quality,
  );
  // Not equals(): its report of two long lists that differ takes minutes.
  expect(
    listEquals(actual, expected),
    isTrue,
    reason:
        '${width}x$height at quality $quality: ${actual.length} bytes, '
        'package:image wrote ${expected.length}',
  );
}

/// Sizes that end inside a block as well as on one.
const _sizes = [(1, 1), (7, 9), (8, 8), (16, 8), (17, 33), (123, 77), (300, 5)];

void main() {
  test('a page is written byte for byte as package:image wrote it', () {
    // Rows of dark strokes with soft edges on white, as text renders, above
    // a picture: a smooth change of colour with grain.
    final random = Random(1);
    const width = 310;
    const height = 437;
    final page = _picture(width, height, (x, y) {
      if (y < 200) {
        final stroke = y % 20 < 12 && x % 9 < 5 && x > 20 && x < width - 20;
        final edge = y % 20 == 12 || x % 9 == 5;
        final grey = stroke ? 0 : (edge ? 128 : 255);
        return (grey, grey, grey, 255);
      }
      final grain = random.nextInt(12);
      return (
        x * 255 ~/ width,
        (y - 200) * 255 ~/ (height - 200),
        (40 + grain + x ~/ 3) & 0xff,
        255,
      );
    });

    // The quality the import writes its pages at.
    _expectSameFile(page, width, height, 85);
    // And the file itself: the pages a PDF imports are not to change with
    // the app's version, so if package:image's encoder ever does, this one
    // is not to follow it.
    expect(
      sha256
          .convert(encodeBgraJpeg(page, width, height, quality: 85))
          .toString(),
      '25cf4197100baad05e76c3fbb670a246b29a6ef71a9c6862df88d58334b6cff5',
    );
  });

  test('so is any picture, at any size and quality', () {
    final random = Random(2);
    final paints = <(int, int, int, int) Function(int x, int y)>[
      (x, y) =>
          (random.nextInt(256), random.nextInt(256), random.nextInt(256), 255),
      (x, y) => (40, 90, 200, 255),
      (x, y) => (255, 255, 255, 255),
      (x, y) => ((x * 31) & 0xff, (y * 17) & 0xff, ((x + y) * 7) & 0xff, 255),
    ];
    for (final (width, height) in _sizes) {
      for (final paint in paints) {
        final picture = _picture(width, height, paint);
        for (final quality in [1, 49, 50, 85, 100]) {
          _expectSameFile(picture, width, height, quality);
        }
      }
    }
  });

  test('a pixel that is not opaque is blended over white the same way', () {
    final random = Random(3);
    for (final (width, height) in _sizes) {
      final picture = _picture(
        width,
        height,
        (x, y) => (
          random.nextInt(256),
          random.nextInt(256),
          random.nextInt(256),
          random.nextInt(256),
        ),
      );
      _expectSameFile(picture, width, height, 85);
    }
  });
}
