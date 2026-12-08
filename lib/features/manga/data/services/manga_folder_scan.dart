import 'package:path/path.dart' as p;

/// The names directly inside one folder.
typedef FolderEntries = ({List<String> files, List<String> folders});

/// How many folders below the picked one are searched. Guards symlink loops
/// (`Directory.list` follows links on iOS) and a whole drive being picked.
const _maxFolderDepth = 4;

const _archiveExtensions = ['.cbz', '.zip', '.cbr', '.rar'];

/// Whether a file in a chosen folder is a manga manifest. A dotfile never is:
/// macOS leaves a metadata file named `._vol.mokuro` beside each file it copies
/// to a drive that isn't its own.
bool isMangaManifestName(String name) =>
    !name.startsWith('.') &&
    const ['.mokuro', '.html'].contains(p.extension(name).toLowerCase());

/// Every manga manifest in the picked folder and the folders under it, as
/// '/'-separated paths relative to it, sorted without regard to case.
///
/// [list] names the files and folders of one folder; its argument is '' for
/// the picked folder. A folder that cannot be listed is skipped, but the
/// picked folder's own failure propagates.
///
/// A volume's images folder (named like a manifest beside it), `_ocr` and dot
/// folders are never listed: they hold hundreds of files, and a SAF listing is
/// one query per folder.
Future<List<String>> findMangaManifests(
  Future<FolderEntries> Function(String relativeDir) list,
) async {
  final found = <String>[];

  Future<void> scan(String dir, int depth) async {
    final FolderEntries entries;
    try {
      entries = await list(dir);
    } catch (_) {
      if (depth == 0) rethrow;
      return;
    }
    String join(String name) => dir.isEmpty ? name : '$dir/$name';
    final manifests = entries.files.where(isMangaManifestName).toList();
    found.addAll(manifests.map(join));
    if (depth >= _maxFolderDepth) return;

    final imageFolders = {
      for (final name in manifests) _volumeName(name).toLowerCase(),
    };
    for (final folder in entries.folders) {
      final lower = folder.toLowerCase();
      if (folder.startsWith('.') ||
          lower == '_ocr' ||
          imageFolders.contains(lower)) {
        continue;
      }
      await scan(join(folder), depth + 1);
    }
  }

  await scan('', 0);
  return found..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
}

/// A manifest's volume name: its file name without `.mokuro`, `.html` or
/// `.mobile.html`.
String _volumeName(String name) {
  final stem = p.basenameWithoutExtension(name);
  return stem.toLowerCase().endsWith('.mobile') &&
          name.toLowerCase().endsWith('.html')
      ? p.withoutExtension(stem)
      : stem;
}

/// The name among [names] that is an archive (`.cbz`, `.zip`, `.cbr`, `.rar`)
/// named after one of [volumeNames], or null. Case is ignored, since Android
/// storage is case-sensitive and mokuro does not change the archive's name.
/// The first in sorted order wins; dotfiles never match.
String? volumeArchiveName(Iterable<String> names, Set<String> volumeNames) {
  final wanted = {for (final name in volumeNames) name.toLowerCase()};
  final matches = [
    for (final name in names)
      if (!name.startsWith('.') &&
          _archiveExtensions.contains(p.extension(name).toLowerCase()) &&
          wanted.contains(p.basenameWithoutExtension(name).toLowerCase()))
        name,
  ]..sort();
  return matches.firstOrNull;
}
