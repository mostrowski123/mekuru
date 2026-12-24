import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/features/backup/data/models/backup_manifest.dart';
import 'package:mekuru/features/backup/data/services/backup_file_manager.dart';
import 'package:mekuru/features/backup/presentation/providers/backup_providers.dart';
import 'package:mekuru/features/backup/presentation/screens/backup_settings_screen.dart';
import 'package:mekuru/features/backup/presentation/widgets/restore_conflict_dialog.dart';
import 'package:mekuru/l10n/generated/app_localizations_en.dart';
import 'package:mekuru/main.dart' show databaseProvider;
import 'package:shared_preferences/shared_preferences.dart';

import '../../shared/test_database.dart';
import '../../test_app.dart';

/// Books with reading data on both sides: the restore asks which to overwrite.
void main() {
  final l10n = AppLocalizationsEn();
  late AppDatabase db;

  BackupBookEntry entry(String title, double progress, DateTime? read) =>
      BackupBookEntry(
        bookKey: 'epub::$title',
        title: title,
        bookType: 'epub',
        readProgress: progress,
        lastReadAt: read,
        bookmarks: const [],
        highlights: const [],
      );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = createTestDatabase();
    for (final (title, progress, read) in [
      ('older in backup', 0.9, DateTime.utc(2026, 12, 1, 12)),
      ('newer in backup', 0.9, DateTime.utc(2026, 1, 1, 12)),
      ('no dates', 0.2, null),
    ]) {
      await db
          .into(db.books)
          .insert(
            BooksCompanion.insert(
              title: title,
              filePath: '/none/$title',
              readProgress: Value(progress),
              lastReadAt: Value(read),
            ),
          );
    }
  });
  tearDown(() => db.close());

  Future<ProviderContainer> pump(WidgetTester tester, Widget home) async {
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        backupHistoryProvider.overrideWith((ref) async => []),
        backupFileManagerProvider.overrideWithValue(
          _FakeFiles([
            entry('older in backup', 0.3, DateTime.utc(2026, 6, 1, 12)),
            entry('newer in backup', 0.4, DateTime.utc(2026, 6, 1, 12)),
            entry('no dates', 0.5, null),
          ]),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: buildLocalizedTestApp(home: home),
      ),
    );
    await tester.pump();
    return container;
  }

  Future<void> restore(WidgetTester tester, ProviderContainer container) async {
    await tester.runAsync(
      () => container
          .read(restoreNotifierProvider.notifier)
          .restoreFromPath('backup.mekuru'),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows both sides and ticks only what the backup has newer', (
    tester,
  ) async {
    final container = await pump(tester, const BackupSettingsScreen());
    await restore(tester, container);

    expect(
      find.text(
        'EPUB\n'
        '${l10n.backupConflictInBackup(progress: '30% · Jun 1, 2026')}\n'
        '${l10n.backupConflictOnDevice(progress: '90% · Dec 1, 2026')}',
      ),
      findsOneWidget,
    );
    final ticked = {
      for (final tile in tester.widgetList<CheckboxListTile>(
        find.descendant(
          of: find.byType(RestoreConflictDialog),
          matching: find.byType(CheckboxListTile),
        ),
      ))
        (tile.title! as Text).data: tile.value,
    };
    expect(ticked, {
      'older in backup': false,
      'newer in backup': true,
      'no dates': true,
    });

    await tester.runAsync(() async {
      await tester.tap(
        find.text(l10n.backupConflictOverwriteSelected(count: 2)),
      );
      while (container.read(restoreNotifierProvider).successMessage == null) {
        await tester.pump();
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
    });
    final progress = {
      for (final book in await db.select(db.books).get())
        book.title: book.readProgress,
    };
    expect(progress, {
      'older in backup': 0.9,
      'newer in backup': 0.4,
      'no dates': 0.5,
    });
    await tester.pumpAndSettle(const Duration(seconds: 6));
  });

  testWidgets('still asks when the screen was closed during the restore', (
    tester,
  ) async {
    final container = await pump(tester, const SizedBox());
    await restore(tester, container);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: buildLocalizedTestApp(home: const BackupSettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(RestoreConflictDialog), findsOneWidget);

    await tester.tap(find.text(l10n.backupConflictSkipAll));
    await tester.pumpAndSettle();
    expect(container.read(restoreNotifierProvider).pendingConflicts, isNull);
  });
}

class _FakeFiles extends BackupFileManager {
  _FakeFiles(this.books);

  final List<BackupBookEntry> books;

  @override
  Future<BackupManifest> importBackupFile(String externalPath) async =>
      BackupManifest(
        version: BackupManifest.currentVersion,
        createdAt: DateTime.utc(2026, 6, 1),
        settings: const BackupSettings(app: {}, reader: {}),
        savedWords: const [],
        books: books,
      );
}
