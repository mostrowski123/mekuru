import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mekuru/features/dictionary/data/services/radical_index.dart';

/// The bundled RADKFILE data, decoded and parsed in one trip off the UI
/// isolate on the first open of a radical picker, and kept for the rest of
/// the run. Read as bytes: `loadString` would decode it in an isolate of its
/// own first, and cache the text when only the parsed index needs to stay.
final radicalIndexProvider = FutureProvider<RadicalIndex>(
  (ref) async =>
      compute(_parse, await rootBundle.load('assets/radicals/radicals.json')),
);

RadicalIndex _parse(ByteData data) => RadicalIndex.parse(
  utf8.decode(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes)),
);
