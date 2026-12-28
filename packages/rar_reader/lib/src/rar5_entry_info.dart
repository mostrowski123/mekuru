import 'dart:io';
import 'dart:typed_data';

/// How entry [number], counted from 1, of the RAR 5 archive at [path] was
/// compressed, for an error report: `RAR 5, algorithm 0, method 5,
/// dictionary 1024 KB, solid`. It names no file. Null for a RAR 4 archive and
/// when the entry's header can't be read.
///
/// Read from the headers themselves, as RARLAB's RAR 5.0 format description
/// lays them out, because libarchive keeps these fields to itself. RAR 7
/// writes algorithm 1, which libarchive decodes as if it were 0.
String? describeRar5Entry(String path, int number) {
  try {
    final file = File(path).openSync();
    try {
      if (file.readSync(8) case [_, _, _, _, _, _, 1, 0]) {
        return _describe(file, number);
      }
      return null;
    } finally {
      file.closeSync();
    }
  } catch (_) {
    return null; // Never in place of the error this is reported with.
  }
}

const _mainHeader = 1;
const _fileHeader = 2;

/// Throws a [RangeError] when the archive ends before that entry.
String? _describe(RandomAccessFile file, int number) {
  var isVolume = false;
  var entry = 0;
  // An archive has few headers that are no entry's. The limit stops a crafted
  // one from being walked to its end.
  for (var headers = 0; headers < 4 * number + 16; headers++) {
    // CRC32 (4 bytes), then the header's size (at most 3) and the header.
    final start = file.positionSync();
    final sizeField = _Fields(file.readSync(7))..skip(4);
    final size = sizeField.next();
    final headerStart = start + sizeField.position;
    file.setPositionSync(headerStart);
    final header = _Fields(file.readSync(size));

    final type = header.next();
    final flags = header.next();
    if (flags & 0x01 != 0) header.next(); // size of the extra area
    final dataSize = flags & 0x02 != 0 ? header.next() : 0;
    if (dataSize < 0) return null; // It would lead back to an earlier header.

    if (type == _mainHeader) {
      isVolume = header.next() & 0x01 != 0;
    } else if (type == _fileHeader && ++entry == number) {
      final fileFlags = header.next();
      header
        ..next() // unpacked size
        ..next(); // attributes
      if (fileFlags & 0x02 != 0) header.skip(4); // modification time
      if (fileFlags & 0x04 != 0) header.skip(4); // CRC32 of the data
      final compression = header.next();
      return [
        'RAR 5',
        'algorithm ${compression & 0x3F}',
        'method ${compression >> 7 & 0x07}',
        'dictionary ${128 << (compression >> 10 & 0x1F)} KB',
        if (compression & 0x40 != 0) 'solid',
        if (isVolume) 'one volume of several',
      ].join(', ');
    }
    file.setPositionSync(headerStart + size + dataSize);
  }
  return null;
}

/// The fields of a header, one after another. Reading past its end throws a
/// [RangeError].
class _Fields {
  _Fields(this._bytes);

  final Uint8List _bytes;
  int position = 0;

  void skip(int bytes) => position += bytes;

  /// A variable-length integer: 7 bits a byte, lowest first, the top bit set
  /// on all but the last.
  int next() {
    var value = 0;
    for (var shift = 0; ; shift += 7) {
      final byte = _bytes[position++];
      value |= (byte & 0x7F) << shift;
      if (byte & 0x80 == 0) return value;
    }
  }
}
