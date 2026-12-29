import 'package:archive/archive_io.dart';

/// The zip read from [input]. ZipDecoder reads anything that isn't a zip (a
/// captive portal's page, an error page served with 200, a download cut off
/// before the zip's end) as an empty archive; this throws a
/// [FormatException] instead.
Archive decodeZip(InputFileStream input) {
  final decoder = ZipDecoder();
  final archive = decoder.decodeStream(input);
  if (archive.isEmpty) throw const FormatException('Not a zip file');
  // The decoder reads sizes that stand after a file as 32 bits, also where they
  // have 64: the size is 0 then, and the encoder writes that on. The list at the
  // end is right. From last to first: of two files with one name the archive has
  // the first.
  for (final file in decoder.directory.fileHeaders.reversed) {
    archive.findFile(file.filename)?.size = file.uncompressedSize;
  }
  return archive;
}
