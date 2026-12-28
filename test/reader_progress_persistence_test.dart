import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/features/reader/data/services/reader_progress_persistence.dart';

void main() {
  group('ReaderProgressPersistence', () {
    test(
      'debounces rapid progress updates and saves only the latest CFI',
      () async {
        final savedEntries = <(String, double)>[];
        final persistence = ReaderProgressPersistence(
          debounceDuration: const Duration(milliseconds: 60),
          saveProgress: (cfi, progress, {href, hrefProgression}) async {
            savedEntries.add((cfi, progress));
          },
        );

        persistence.queueSave('cfi-1', 0.1);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        persistence.queueSave('cfi-2', 0.2);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        persistence.queueSave('cfi-3', 0.3);
        await Future<void>.delayed(const Duration(milliseconds: 80));

        expect(savedEntries, [('cfi-3', 0.3)]);
        await persistence.dispose();
      },
    );

    test('does not save duplicate CFIs repeatedly', () async {
      final savedEntries = <(String, double)>[];
      final persistence = ReaderProgressPersistence(
        debounceDuration: const Duration(milliseconds: 40),
        saveProgress: (cfi, progress, {href, hrefProgression}) async {
          savedEntries.add((cfi, progress));
        },
      );

      persistence.queueSave('same-cfi', 0.5);
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(savedEntries, [('same-cfi', 0.5)]);

      persistence.queueSave('same-cfi', 0.5);
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(savedEntries, [('same-cfi', 0.5)]);
      await persistence.dispose();
    });

    group('a page turned to and straight back from is not the place', () {
      late List<(String, double)> savedEntries;
      late List<Completer<void>> underWay;
      late ReaderProgressPersistence persistence;

      setUp(() {
        savedEntries = [];
        underWay = [];
        persistence = ReaderProgressPersistence(
          debounceDuration: const Duration(milliseconds: 40),
          saveProgress: (cfi, progress, {href, hrefProgression}) {
            savedEntries.add((cfi, progress));
            underWay.add(Completer());
            return underWay.last.future;
          },
        );
      });

      test('while its save is queued', () async {
        persistence.queueSave('page-1', 0.1);
        await Future<void>.delayed(const Duration(milliseconds: 60));
        underWay.single.complete();
        await pumpEventQueue();

        persistence.queueSave('page-2', 0.2);
        await Future<void>.delayed(const Duration(milliseconds: 10));
        persistence.queueSave('page-1', 0.1);
        await Future<void>.delayed(const Duration(milliseconds: 60));
        expect(savedEntries, [('page-1', 0.1)]);
        await persistence.dispose();
      });

      test('while its save is under way', () async {
        persistence.queueSave('page-1', 0.1);
        await Future<void>.delayed(const Duration(milliseconds: 60));
        underWay.single.complete();
        await pumpEventQueue();

        persistence.queueSave('page-2', 0.2);
        await Future<void>.delayed(const Duration(milliseconds: 60));
        persistence.queueSave('page-1', 0.1);
        await Future<void>.delayed(const Duration(milliseconds: 60));
        expect(savedEntries.last, ('page-1', 0.1));
        expect(savedEntries, hasLength(3));
        for (final save in underWay.skip(1)) {
          save.complete();
        }
        await persistence.dispose();
      });
    });

    test('a save that failed is tried again for the same place', () async {
      final savedEntries = <String>[];
      final persistence = ReaderProgressPersistence(
        debounceDuration: const Duration(seconds: 5),
        saveProgress: (cfi, progress, {href, hrefProgression}) async {
          savedEntries.add(cfi);
          if (savedEntries.length == 1) throw StateError('not saved');
        },
      );

      persistence.queueSave('cfi-1', 0.1);
      await expectLater(persistence.flush(), throwsStateError);
      persistence.queueSave('cfi-1', 0.1);
      await persistence.flush();
      persistence.queueSave('cfi-1', 0.1);
      await persistence.flush();
      expect(savedEntries, ['cfi-1', 'cfi-1']);
      await persistence.dispose();
    });

    test('flush saves queued progress immediately', () async {
      final savedEntries = <(String, double)>[];
      final persistence = ReaderProgressPersistence(
        debounceDuration: const Duration(seconds: 5),
        saveProgress: (cfi, progress, {href, hrefProgression}) async {
          savedEntries.add((cfi, progress));
        },
      );

      persistence.queueSave('queued-cfi', 0.7);
      await persistence.flush();

      expect(savedEntries, [('queued-cfi', 0.7)]);
      await persistence.dispose();
    });

    test('saves the last place again, also while it is being saved', () async {
      final savedEntries = <(String, double, String?)>[];
      final firstSave = Completer<void>();
      final persistence = ReaderProgressPersistence(
        debounceDuration: const Duration(seconds: 5),
        saveProgress: (cfi, progress, {href, hrefProgression}) async {
          savedEntries.add((cfi, progress, href));
          await firstSave.future;
        },
      );
      await persistence.saveAgain();
      expect(savedEntries, isEmpty);

      persistence.queueSave('cfi-1', 0.1, href: 'c1.xhtml');
      final saving = persistence.flush();
      final again = persistence.saveAgain();
      firstSave.complete();
      await saving;
      await again;
      await persistence.saveAgain();
      expect(savedEntries, List.filled(3, ('cfi-1', 0.1, 'c1.xhtml')));
      await persistence.dispose();
    });
  });
}
