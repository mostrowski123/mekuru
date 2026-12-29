import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../shared/end_background_work.dart';
import 'server_downloads_app.dart';

/// Books from a server, from the tap to the library.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final answers in [true, false]) {
    testWidgets('on iOS ending the background work stops a book '
        '${answers ? 'that waits for its next try' : 'being fetched'}', (
      tester,
    ) async {
      await inApp(
        tester,
        () => onIos(() async {
          // Fails, or says nothing at all.
          answer = (request) async {
            if (!answers) return Completer<void>().future;
            request.response.statusCode = HttpStatus.internalServerError;
            await request.response.close();
          };
          await downloadBook();
          // After the second try, the next one is four seconds away.
          await until(() => asked == (answers ? 2 : 1));
          await Future<void>.delayed(const Duration(milliseconds: 500));
          final before = asked;

          final stopped = Stopwatch()..start();
          await endBackgroundWork();
          await until(() => waiting().isEmpty);

          expect(stopped.elapsed, lessThan(const Duration(seconds: 3)));
          expect(asked, before);
          expect(await message(tester), l10n.serverBrowseDownloadStopped);
        }),
      );
    });
  }
}
