import 'dart:convert';
import 'dart:io';

import 'package:mekuru/core/platform/file_pick.dart';
import 'package:mekuru/core/utils/atomic_file.dart';
import 'package:mekuru/features/backup/data/models/backup_kind.dart';
import 'package:mekuru/features/backup/data/models/backup_manifest.dart';
import 'package:mekuru/features/backup/data/services/backup_serializer.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

/// Info about a backup file on disk.
class BackupFileInfo {
  final String filePath;
  final String fileName;
  final DateTime createdAt;
  final int sizeBytes;
  final bool isAuto;

  const BackupFileInfo({
    required this.filePath,
    required this.fileName,
    required this.createdAt,
    required this.sizeBytes,
    required this.isAuto,
  });
}

/// Handles reading/writing/listing/pruning backup files on disk.
class BackupFileManager {
  static const String _backupDirName = 'backups';
  static const String _autoPrefix = 'auto_';
  static const String _manualPrefix = 'manual_';
  static const String _extension = '.mekuru';
  static const int maxAutoBackups = 5;

  /// Creates a backup file and returns its path.
  Future<File> createBackupFile(
    BackupManifest manifest, {
    bool isAuto = false,
  }) async {
    final dir = await _getBackupDirectory();
    final prefix = isAuto ? _autoPrefix : _manualPrefix;
    final timestamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .split('.')
        .first;
    final fileName = '${prefix}backup_$timestamp$_extension';
    final file = File(path.join(dir.path, fileName));

    final json = BackupSerializer.encode(manifest);
    // Never a file cut short by a full disk or a killed app: it would be
    // listed, and exported, like any other.
    await writeStringAtomic(file, json);

    if (isAuto) {
      await _pruneOldAutoBackups(dir);
    }

    return file;
  }

  /// Lists all available backup files, sorted newest first.
  Future<List<BackupFileInfo>> listBackups() async {
    final dir = await _getBackupDirectory();
    if (!dir.existsSync()) return [];

    final files = dir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith(_extension))
        .toList();

    final infos = <BackupFileInfo>[];
    for (final file in files) {
      final stat = await file.stat();
      final name = path.basename(file.path);
      infos.add(
        BackupFileInfo(
          filePath: file.path,
          fileName: name,
          createdAt: stat.modified,
          sizeBytes: stat.size,
          isAuto: name.startsWith(_autoPrefix),
        ),
      );
    }

    infos.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return infos;
  }

  /// Reads and parses a backup file.
  Future<BackupManifest> readBackupFile(String filePath) async {
    final file = File(filePath);
    if (!file.existsSync()) {
      throw BackupFormatException('File not found: $filePath');
    }
    final content = await file.readAsString();
    return BackupSerializer.decode(content);
  }

  /// The first of [backups] that can be read back, or null without one:
  /// versions before 1.83.2 could leave a file cut short.
  Future<BackupFileInfo?> latestReadable(List<BackupFileInfo> backups) async {
    for (final backup in backups) {
      try {
        await readBackupFile(backup.filePath);
        return backup;
      } on BackupFormatException {
        continue;
      } on FileSystemException {
        continue; // Also what bytes that aren't UTF-8 throw.
      }
    }
    return null;
  }

  /// Lets the user choose where a copy of the backup at [filePath] goes.
  /// The save takes a copy in the temp folder: the iOS document picker moves
  /// the file it is given, and the backup stays in the history.
  Future<FileDialogResult<void>> exportBackupFile(String filePath) async {
    final copy = await File(filePath).copy(
      path.join((await getTemporaryDirectory()).path, path.basename(filePath)),
    );
    return saveFile(copy.path, mimeType: 'application/octet-stream');
  }

  /// Copies an external backup file (from file picker) to the backup directory
  /// and parses it.
  Future<BackupManifest> importBackupFile(String externalPath) async {
    final bytes = await File(externalPath).readAsBytes();
    if (BackupKind.isZipSignature(bytes)) {
      // A zip is the full backup kind; say so instead of "invalid JSON".
      throw const WrongBackupKindException(BackupKind.full);
    }
    return BackupSerializer.decode(utf8.decode(bytes));
  }

  /// Opens the system picker for a reading data backup and vets the pick:
  /// [WrongBackupKindException] when the file is a zip (a full backup),
  /// [BackupFormatException] for any other non-`.mekuru` file.
  static Future<FileDialogResult<List<String>>> pickReadingDataBackup() async {
    // The filter greys out nothing on Android, which has no MIME type for
    // .mekuru: the checks below are what keep other files out.
    final picked = await pickFiles(extensions: const ['mekuru']);
    if (picked case FileDialogDone(value: [final path, ...])) {
      final head = await File(
        path,
      ).openRead(0, 4).fold<List<int>>([], (acc, chunk) => acc..addAll(chunk));
      if (BackupKind.isZipSignature(head)) {
        throw const WrongBackupKindException(BackupKind.full);
      }
      if (!path.endsWith(_extension)) {
        throw BackupFormatException('Not a $_extension file');
      }
    }
    return picked;
  }

  /// Deletes a backup file.
  Future<void> deleteBackupFile(String filePath) async {
    final file = File(filePath);
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<Directory> _getBackupDirectory() async {
    final appDir = await getApplicationSupportDirectory();
    final backupDir = Directory(path.join(appDir.path, _backupDirName));
    if (!backupDir.existsSync()) {
      await backupDir.create(recursive: true);
    }
    return backupDir;
  }

  /// A backup is one JSON object, so a whole one ends in its brace.
  static bool _isCutShort(File file) {
    final raf = file.openSync();
    try {
      final length = raf.lengthSync();
      if (length == 0) return true;
      raf.setPositionSync(length - 1);
      return raf.readByteSync() != 0x7D;
    } finally {
      raf.closeSync();
    }
  }

  Future<void> _pruneOldAutoBackups(Directory dir) async {
    // What a killed write left: [writeStringAtomic] renames it when whole.
    for (final file in dir.listSync().whereType<File>()) {
      if (file.path.endsWith('$_extension.tmp')) file.deleteSync();
    }
    final autoFiles = dir
        .listSync()
        .whereType<File>()
        .where(
          (f) =>
              path.basename(f.path).startsWith(_autoPrefix) &&
              f.path.endsWith(_extension),
        )
        .toList();

    if (autoFiles.length <= maxAutoBackups) return;

    // Files cut short first, so they never push out one that can be
    // restored; then the oldest.
    final order = {
      for (final file in autoFiles)
        file.path: (
          _isCutShort(file) ? 0 : 1,
          file.statSync().modified.millisecondsSinceEpoch,
        ),
    };
    autoFiles.sort((a, b) {
      final (cutA, timeA) = order[a.path]!;
      final (cutB, timeB) = order[b.path]!;
      return cutA != cutB ? cutA - cutB : timeA.compareTo(timeB);
    });

    final toDelete = autoFiles.sublist(0, autoFiles.length - maxAutoBackups);
    for (final file in toDelete) {
      await file.delete();
    }
  }
}
