import 'dart:typed_data';

/// Encodes [width] x [height] pixels, four bytes each in the order blue,
/// green, red, alpha, as a baseline JPEG with no chroma subsampling.
///
/// It writes the very bytes package:image's `encodeJpg` writes for the same
/// pixels (`Image.fromBytes(..., order: ChannelOrder.bgra)`), which
/// test/features/manga/bgra_jpeg_test.dart holds it to. It is that encoder
/// (JpegEncoder, copyright (c) 2013-2022 Brendan Duncan, MIT licence; itself
/// from owencm/javascript-jpeg-encoder) reading the pixels where they are,
/// with no `Image` built from them and no `Pixel` object for each one. The
/// arithmetic is kept step for step, since the bytes depend on it: the
/// integer colour conversion, every value the DCT stores rounded to single
/// precision, the rounding of the quantised values.
///
/// A pixel that is not opaque is blended over white where it lies in
/// [bgra], only because that encoder does so in its copy: a page PDFium
/// rendered has none.
Uint8List encodeBgraJpeg(
  Uint8List bgra,
  int width,
  int height, {
  required int quality,
}) {
  final q = quality.clamp(1, 100);
  // How far the standard tables are scaled, in hundredths.
  final scale = q < 50 ? (5000 / q).floor() : 200 - q * 2;
  return _Encoder(scale, width, height).encode(bgra);
}

/// What one kind of block, brightness or colour, is quantised and coded with.
class _Tables {
  _Tables(List<int> base, int scale, {required this.dc, required this.ac}) {
    for (var i = 0; i < 64; i++) {
      quant[_zigzag[i]] = ((base[i] * scale + 50) / 100).floor().clamp(1, 255);
    }
    for (var k = 0; k < 64; k++) {
      divisors[k] =
          1.0 /
          (quant[_zigzag[k]] * _aanScale[k >> 3] * _aanScale[k & 7] * 8.0);
    }
  }

  /// In zigzag order, as the file stores it.
  final quant = Uint8List(64);

  /// What a coefficient is multiplied by: the quantiser and the scale the
  /// DCT leaves out, in one.
  final divisors = Float32List(64);
  final _Huffman dc;
  final _Huffman ac;
}

/// The code and its length in bits for each symbol.
class _Huffman {
  _Huffman(this.counts, this.values) {
    var next = 0;
    var at = 0;
    for (var length = 1; length <= 16; length++) {
      for (var n = 0; n < counts[length - 1]; n++) {
        code[values[at]] = next;
        size[values[at]] = length;
        at++;
        next++;
      }
      next *= 2;
    }
  }

  /// How many codes there are of each length from 1 to 16 bits.
  final List<int> counts;

  /// The symbols, shortest code first.
  final List<int> values;
  final code = Uint16List(256);
  final size = Uint8List(256);
}

class _Encoder {
  _Encoder(int scale, this._width, this._height)
    : _luma = _Tables(
        _lumaBase,
        scale,
        dc: _Huffman(_dcLumaCounts, _dcValues),
        ac: _Huffman(_acLumaCounts, _acLumaValues),
      ),
      _chroma = _Tables(
        _chromaBase,
        scale,
        dc: _Huffman(_dcChromaCounts, _dcValues),
        ac: _Huffman(_acChromaCounts, _acChromaValues),
      ),
      _out = Uint8List(_width * _height ~/ 2 + 4096);

  final int _width;
  final int _height;
  final _Tables _luma;
  final _Tables _chroma;

  final _coefficients = Int32List(64);

  /// The file so far: its first [_length] bytes.
  Uint8List _out;
  int _length = 0;

  /// The bits not yet in [_out]: the low [_pendingCount] bits of [_pending].
  int _pending = 0;
  int _pendingCount = 0;

  Uint8List encode(Uint8List bgra) {
    final width = _width;
    final height = _height;
    _writeHeaders();

    var dcY = 0;
    var dcU = 0;
    var dcV = 0;
    final y = Float32List(64);
    final u = Float32List(64);
    final v = Float32List(64);
    final stride = width * 4;
    for (var top = 0; top < height; top += 8) {
      for (var left = 0; left < width; left += 8) {
        // Three blocks of 64 codes, none longer than 31 bits, with a zero
        // after every byte: under 1,500 bytes.
        if (_length + 2048 > _out.length) _grow();
        // The bits set in every pixel of the block and in any. Where the two
        // agree for a whole component, its 64 values are one value.
        var inAll = -1;
        var inAny = 0;
        var pos = 0;
        for (var row = 0; row < 8; row++) {
          // Past the bottom or the right edge, the last row or column again.
          final line = top + row < height ? top + row : height - 1;
          final lineStart = line * stride;
          for (var col = 0; col < 8; col++) {
            final column = left + col < width ? left + col : width - 1;
            final at = lineStart + column * 4;
            var b = bgra[at];
            var g = bgra[at + 1];
            var r = bgra[at + 2];
            final alpha = bgra[at + 3];
            if (alpha != 255) {
              final a = alpha / 255;
              final rest = 1.0 - a;
              r = (r * a + 255 * rest).round();
              g = (g * a + 255 * rest).round();
              b = (b * a + 255 * rest).round();
              bgra[at] = b;
              bgra[at + 1] = g;
              bgra[at + 2] = r;
            }
            // Each from 0 to 255.
            final luma = (19595 * r + 38470 * g + 7471 * b + 0x8000) >> 16;
            final blue = (-11059 * r - 21709 * g + 32768 * b + 0x807FFF) >> 16;
            final red = (32768 * r - 27439 * g - 5329 * b + 0x807FFF) >> 16;
            y[pos] = luma - 128.0;
            u[pos] = blue - 128.0;
            v[pos] = red - 128.0;
            final packed = luma | blue << 8 | red << 16;
            inAll &= packed;
            inAny |= packed;
            pos++;
          }
        }
        final varying = inAll ^ inAny;
        dcY = _writeBlock(y, _luma, dcY, flat: varying & 0xff == 0);
        dcU = _writeBlock(u, _chroma, dcU, flat: varying & 0xff00 == 0);
        dcV = _writeBlock(v, _chroma, dcV, flat: varying & 0xff0000 == 0);
      }
    }

    // Ones up to the end of the byte, and a whole byte of them when it has
    // just ended. Then the end marker.
    final fill = 8 - _pendingCount;
    _writeBits((1 << fill) - 1, fill);
    _out[_length++] = 0xff;
    _out[_length++] = 0xd9;
    return Uint8List.sublistView(_out, 0, _length);
  }

  void _grow() {
    final bigger = Uint8List(_out.length * 2);
    bigger.setRange(0, _length, _out);
    _out = bigger;
  }

  void _writeBits(int bits, int count) {
    final pending = (_pending << count) | bits;
    var pendingCount = _pendingCount + count;
    final out = _out;
    var length = _length;
    while (pendingCount >= 8) {
      pendingCount -= 8;
      final byte = (pending >> pendingCount) & 0xff;
      out[length++] = byte;
      // So that no byte of the picture reads as a marker.
      if (byte == 0xff) out[length++] = 0;
    }
    _length = length;
    _pending = pending & ((1 << pendingCount) - 1);
    _pendingCount = pendingCount;
  }

  /// Transforms, quantises and writes the 8x8 [block], whose predecessor's
  /// first coefficient was [previousDc]; returns its own. [flat] says its 64
  /// values are one value, as in a margin, or in the colour of a grey page.
  int _writeBlock(
    Float32List block,
    _Tables tables,
    int previousDc, {
    required bool flat,
  }) {
    final du = _coefficients;
    final divisors = tables.divisors;
    // Where the last coefficient that is not zero is.
    var last = 0;
    if (flat) {
      // Equal values transform to their sum and 63 zeroes, and nothing is
      // rounded on the way, so the transform need not be run to know it.
      du[0] = _rounded(block[0] * 64 * divisors[0]);
    } else {
      _transform(block, 1, 8);
      _transform(block, 8, 1);
      for (var i = 0; i < 64; ++i) {
        du[_zigzag[i]] = _rounded(block[i] * divisors[i]);
      }
      last = 63;
      while (last > 0 && du[last] == 0) {
        last--;
      }
    }

    _writeValue(du[0] - previousDc, tables.dc, 0);
    final ac = tables.ac;
    var i = 1;
    while (i <= last) {
      final start = i;
      while (du[i] == 0) {
        i++;
      }
      final zeroes = i - start;
      // 0xf0 stands for sixteen zeroes.
      for (var n = zeroes >> 4; n > 0; n--) {
        _writeBits(ac.code[0xf0], ac.size[0xf0]);
      }
      _writeValue(du[i], ac, zeroes & 0xf);
      i++;
    }
    // 0 ends a block whose last coefficients are zero.
    if (last != 63) _writeBits(ac.code[0], ac.size[0]);
    return du[0];
  }

  /// Half goes away from zero.
  static int _rounded(double value) =>
      value > 0.0 ? (value + 0.5).toInt() : (value - 0.5).toInt();

  /// Writes [value], which [zeroes] zero coefficients come before: the
  /// number of bits it takes, Huffman coded together with [zeroes], then
  /// those bits. A negative value counts up from the lowest that takes as
  /// many.
  void _writeValue(int value, _Huffman table, int zeroes) {
    final count = value.abs().bitLength;
    final symbol = (zeroes << 4) + count;
    _writeBits(table.code[symbol], table.size[symbol]);
    _writeBits(value < 0 ? value + (1 << count) - 1 : value, count);
  }

  /// One pass of the DCT (Arai, Agui and Nakajima's, as in the Independent
  /// JPEG Group's jfdctflt.c) over the eight rows or the eight columns of
  /// [data]: [step] apart within one, [next] from one to the next.
  static void _transform(Float32List data, int step, int next) {
    var off = 0;
    for (var i = 0; i < 8; ++i) {
      final d0 = data[off];
      final d1 = data[off + step];
      final d2 = data[off + step * 2];
      final d3 = data[off + step * 3];
      final d4 = data[off + step * 4];
      final d5 = data[off + step * 5];
      final d6 = data[off + step * 6];
      final d7 = data[off + step * 7];

      final tmp0 = d0 + d7;
      final tmp7 = d0 - d7;
      final tmp1 = d1 + d6;
      final tmp6 = d1 - d6;
      final tmp2 = d2 + d5;
      final tmp5 = d2 - d5;
      final tmp3 = d3 + d4;
      final tmp4 = d3 - d4;

      // Even part.
      var tmp10 = tmp0 + tmp3;
      final tmp13 = tmp0 - tmp3;
      var tmp11 = tmp1 + tmp2;
      var tmp12 = tmp1 - tmp2;

      data[off] = tmp10 + tmp11;
      data[off + step * 4] = tmp10 - tmp11;

      final z1 = (tmp12 + tmp13) * 0.707106781;
      data[off + step * 2] = tmp13 + z1;
      data[off + step * 6] = tmp13 - z1;

      // Odd part.
      tmp10 = tmp4 + tmp5;
      tmp11 = tmp5 + tmp6;
      tmp12 = tmp6 + tmp7;

      final z5 = (tmp10 - tmp12) * 0.382683433;
      final z2 = 0.541196100 * tmp10 + z5;
      final z4 = 1.306562965 * tmp12 + z5;
      final z3 = tmp11 * 0.707106781;

      final z11 = tmp7 + z3;
      final z13 = tmp7 - z3;

      data[off + step * 5] = z13 + z2;
      data[off + step * 3] = z13 - z2;
      data[off + step] = z11 + z4;
      data[off + step * 7] = z11 - z4;

      off += next;
    }
  }

  void _writeHeaders() {
    // Start of image, then JFIF 1.1 with square pixels and no thumbnail.
    _add(const [0xff, 0xd8, 0xff, 0xe0, 0, 16, 0x4a, 0x46, 0x49, 0x46, 0]);
    _add(const [1, 1, 0, 0, 1, 0, 1, 0, 0]);
    // The two quantisation tables.
    _add(const [0xff, 0xdb, 0, 132, 0]);
    _add(_luma.quant);
    _add(const [1]);
    _add(_chroma.quant);
    // The frame: 8 bits, three components, none subsampled.
    _add(const [0xff, 0xc0, 0, 17, 8]);
    _add([_height >> 8, _height & 0xff, _width >> 8, _width & 0xff]);
    _add(const [3, 1, 0x11, 0, 2, 0x11, 1, 3, 0x11, 1]);
    // The four Huffman tables.
    _add(const [0xff, 0xc4, 0x01, 0xa2]);
    for (final (id, table) in [
      (0x00, _luma.dc),
      (0x10, _luma.ac),
      (0x01, _chroma.dc),
      (0x11, _chroma.ac),
    ]) {
      _add([id]);
      _add(table.counts);
      _add(table.values);
    }
    // The scan: every coefficient of all three components.
    _add(const [0xff, 0xda, 0, 12, 3, 1, 0, 2, 0x11, 3, 0x11, 0, 63, 0]);
  }

  void _add(List<int> bytes) {
    _out.setAll(_length, bytes);
    _length += bytes.length;
  }
}

const _aanScale = <double>[
  1.0, 1.387039845, 1.306562965, 1.175875602, //
  1.0, 0.785694958, 0.541196100, 0.275899379,
];

/// Where each coefficient of a block goes in zigzag order.
const _zigzag = <int>[
  0, 1, 5, 6, 14, 15, 27, 28, //
  2, 4, 7, 13, 16, 26, 29, 42,
  3, 8, 12, 17, 25, 30, 41, 43,
  9, 11, 18, 24, 31, 40, 44, 53,
  10, 19, 23, 32, 39, 45, 52, 54,
  20, 22, 33, 38, 46, 51, 55, 60,
  21, 34, 37, 47, 50, 56, 59, 61,
  35, 36, 48, 49, 57, 58, 62, 63,
];

// The quantisation and Huffman tables of the JPEG standard's Annex K.
const _lumaBase = <int>[
  16, 11, 10, 16, 24, 40, 51, 61, //
  12, 12, 14, 19, 26, 58, 60, 55,
  14, 13, 16, 24, 40, 57, 69, 56,
  14, 17, 22, 29, 51, 87, 80, 62,
  18, 22, 37, 56, 68, 109, 103, 77,
  24, 35, 55, 64, 81, 104, 113, 92,
  49, 64, 78, 87, 103, 121, 120, 101,
  72, 92, 95, 98, 112, 100, 103, 99,
];
const _chromaBase = <int>[
  17, 18, 24, 47, 99, 99, 99, 99, //
  18, 21, 26, 66, 99, 99, 99, 99,
  24, 26, 56, 99, 99, 99, 99, 99,
  47, 66, 99, 99, 99, 99, 99, 99,
  99, 99, 99, 99, 99, 99, 99, 99,
  99, 99, 99, 99, 99, 99, 99, 99,
  99, 99, 99, 99, 99, 99, 99, 99,
  99, 99, 99, 99, 99, 99, 99, 99,
];
const _dcValues = <int>[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11];
const _dcLumaCounts = <int>[
  0, 1, 5, 1, 1, 1, 1, 1, //
  1, 0, 0, 0, 0, 0, 0, 0,
];
const _dcChromaCounts = <int>[
  0, 3, 1, 1, 1, 1, 1, 1, //
  1, 1, 1, 0, 0, 0, 0, 0,
];
const _acLumaCounts = <int>[
  0, 2, 1, 3, 3, 2, 4, 3, //
  5, 5, 4, 4, 0, 0, 1, 0x7d,
];
const _acChromaCounts = <int>[
  0, 2, 1, 2, 4, 4, 3, 4, //
  7, 5, 4, 4, 0, 1, 2, 0x77,
];
const _acLumaValues = <int>[
  0x01, 0x02, 0x03, 0x00, 0x04, 0x11, 0x05, 0x12, //
  0x21, 0x31, 0x41, 0x06, 0x13, 0x51, 0x61, 0x07,
  0x22, 0x71, 0x14, 0x32, 0x81, 0x91, 0xa1, 0x08,
  0x23, 0x42, 0xb1, 0xc1, 0x15, 0x52, 0xd1, 0xf0,
  0x24, 0x33, 0x62, 0x72, 0x82, 0x09, 0x0a, 0x16,
  0x17, 0x18, 0x19, 0x1a, 0x25, 0x26, 0x27, 0x28,
  0x29, 0x2a, 0x34, 0x35, 0x36, 0x37, 0x38, 0x39,
  0x3a, 0x43, 0x44, 0x45, 0x46, 0x47, 0x48, 0x49,
  0x4a, 0x53, 0x54, 0x55, 0x56, 0x57, 0x58, 0x59,
  0x5a, 0x63, 0x64, 0x65, 0x66, 0x67, 0x68, 0x69,
  0x6a, 0x73, 0x74, 0x75, 0x76, 0x77, 0x78, 0x79,
  0x7a, 0x83, 0x84, 0x85, 0x86, 0x87, 0x88, 0x89,
  0x8a, 0x92, 0x93, 0x94, 0x95, 0x96, 0x97, 0x98,
  0x99, 0x9a, 0xa2, 0xa3, 0xa4, 0xa5, 0xa6, 0xa7,
  0xa8, 0xa9, 0xaa, 0xb2, 0xb3, 0xb4, 0xb5, 0xb6,
  0xb7, 0xb8, 0xb9, 0xba, 0xc2, 0xc3, 0xc4, 0xc5,
  0xc6, 0xc7, 0xc8, 0xc9, 0xca, 0xd2, 0xd3, 0xd4,
  0xd5, 0xd6, 0xd7, 0xd8, 0xd9, 0xda, 0xe1, 0xe2,
  0xe3, 0xe4, 0xe5, 0xe6, 0xe7, 0xe8, 0xe9, 0xea,
  0xf1, 0xf2, 0xf3, 0xf4, 0xf5, 0xf6, 0xf7, 0xf8,
  0xf9, 0xfa,
];
const _acChromaValues = <int>[
  0x00, 0x01, 0x02, 0x03, 0x11, 0x04, 0x05, 0x21, //
  0x31, 0x06, 0x12, 0x41, 0x51, 0x07, 0x61, 0x71,
  0x13, 0x22, 0x32, 0x81, 0x08, 0x14, 0x42, 0x91,
  0xa1, 0xb1, 0xc1, 0x09, 0x23, 0x33, 0x52, 0xf0,
  0x15, 0x62, 0x72, 0xd1, 0x0a, 0x16, 0x24, 0x34,
  0xe1, 0x25, 0xf1, 0x17, 0x18, 0x19, 0x1a, 0x26,
  0x27, 0x28, 0x29, 0x2a, 0x35, 0x36, 0x37, 0x38,
  0x39, 0x3a, 0x43, 0x44, 0x45, 0x46, 0x47, 0x48,
  0x49, 0x4a, 0x53, 0x54, 0x55, 0x56, 0x57, 0x58,
  0x59, 0x5a, 0x63, 0x64, 0x65, 0x66, 0x67, 0x68,
  0x69, 0x6a, 0x73, 0x74, 0x75, 0x76, 0x77, 0x78,
  0x79, 0x7a, 0x82, 0x83, 0x84, 0x85, 0x86, 0x87,
  0x88, 0x89, 0x8a, 0x92, 0x93, 0x94, 0x95, 0x96,
  0x97, 0x98, 0x99, 0x9a, 0xa2, 0xa3, 0xa4, 0xa5,
  0xa6, 0xa7, 0xa8, 0xa9, 0xaa, 0xb2, 0xb3, 0xb4,
  0xb5, 0xb6, 0xb7, 0xb8, 0xb9, 0xba, 0xc2, 0xc3,
  0xc4, 0xc5, 0xc6, 0xc7, 0xc8, 0xc9, 0xca, 0xd2,
  0xd3, 0xd4, 0xd5, 0xd6, 0xd7, 0xd8, 0xd9, 0xda,
  0xe2, 0xe3, 0xe4, 0xe5, 0xe6, 0xe7, 0xe8, 0xe9,
  0xea, 0xf2, 0xf3, 0xf4, 0xf5, 0xf6, 0xf7, 0xf8,
  0xf9, 0xfa,
];
