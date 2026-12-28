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
