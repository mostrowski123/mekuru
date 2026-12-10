import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:integration_test/integration_test_driver.dart';

/// The lines the app's own test reporter can end with.
final _ending = RegExp(
  r'All tests passed!|All tests skipped\.|Some tests failed\.',
);

/// The reporter's last line, once the app has printed it.
final _lastLine = Completer<String>();

/// `integrationDriver()` with two additions.
///
/// It prints what the app prints: `flutter drive` shows none of it for an iOS
/// simulator, so a run would not even name its tests.
///
/// It fails unless the app's reporter ends without a failure: the result the
/// app hands the driver holds only failures inside testWidgets, not one in a
/// plain test() or a setUpAll.
Future<void> main() async {
  await _echoAppOutput();
  await integrationDriver(
    responseDataCallback: (data) async {
      final line = await _lastLine.future.timeout(
        const Duration(seconds: 30),
        onTimeout: () => '',
      );
      if (line != 'All tests passed!' && line != 'All tests skipped.') {
        stdout.writeln(
          "Failed all the same: the app's own test reporter ended with "
          '"$line".',
        );
        await stdout.flush();
        exit(1);
      }
      await writeResponseData(data);
    },
  );
}

/// `flutter drive` starts the app paused and [integrationDriver] resumes it,
/// so listening first misses nothing, however short the tests.
Future<void> _echoAppOutput() async {
  final service = Uri.parse(Platform.environment['VM_SERVICE_URL']!);
  final socket = await WebSocket.connect(
    '${service.replace(scheme: 'ws')}${service.path.endsWith('/') ? '' : '/'}ws',
  );
  final listening = Completer<void>();
  // The end of what was printed: a line can arrive in pieces.
  var tail = '';
  socket.listen((message) {
    final json = jsonDecode(message as String) as Map<String, dynamic>;
    if (json['id'] == 'listen') return listening.complete();
    final event = (json['params'] as Map<String, dynamic>?)?['event'];
    if (event is! Map || event['kind'] != 'WriteEvent') return;
    final text = utf8.decode(base64.decode(event['bytes'] as String));
    stdout.write(text);
    tail = (tail + text).split('\n').last;
    final line = _ending.stringMatch(tail);
    if (line != null && !_lastLine.isCompleted) _lastLine.complete(line);
  });
  socket.add(
    jsonEncode({
      'jsonrpc': '2.0',
      'id': 'listen',
      'method': 'streamListen',
      'params': {'streamId': 'Stdout'},
    }),
  );
  await listening.future;
}
