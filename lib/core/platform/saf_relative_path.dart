import 'package:path/path.dart' as p;

/// [relativePath] as a '/'-separated folder inside a granted tree: '' for the
/// tree's root.
String normalizeSafRelativeDir(String relativePath) {
  final normalized = relativePath.replaceAll('\\', '/');
  if (normalized.isEmpty || normalized == '.') return '';
  return normalized;
}

/// [parts] joined into one '/'-separated path inside a granted tree; empty
/// parts are left out.
String joinSafRelative(List<String> parts) {
  final filtered = parts
      .map((s) => s.replaceAll('\\', '/'))
      .where((s) => s.isNotEmpty && s != '.')
      .toList();
  if (filtered.isEmpty) return '';
  return p.posix.joinAll(filtered);
}
