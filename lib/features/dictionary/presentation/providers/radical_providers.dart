import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mekuru/features/dictionary/data/services/radical_index.dart';

/// The bundled RADKFILE data, parsed off the UI isolate on the first open of
/// a radical picker and kept for the rest of the run (about half a megabyte).
/// Uncached: the parsed index is all that needs to stay.
final radicalIndexProvider = FutureProvider<RadicalIndex>(
  (ref) async => compute(
    RadicalIndex.parse,
    await rootBundle.loadString('assets/radicals/radicals.json', cache: false),
  ),
);
