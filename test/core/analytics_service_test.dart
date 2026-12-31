import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/core/services/analytics_service.dart';

/// Records what reaches Firebase, in order.
class _FakeAnalytics extends Fake implements FirebaseAnalytics {
  final List<String> calls = [];
  Object? enableError;
  Object? eventError;
  Object? transactionError;

  @override
  Future<void> setAnalyticsCollectionEnabled(bool enabled) async {
    calls.add('enabled($enabled)');
    if (enableError case final error?) throw error;
  }

  @override
  Future<void> setUserProperty({
    required String name,
    required String? value,
    AnalyticsCallOptions? callOptions,
  }) async => calls.add('property($name, $value)');

  @override
  Future<void> logEvent({
    required String name,
    List<AnalyticsEventItem>? items,
    Map<String, Object>? parameters,
    AnalyticsCallOptions? callOptions,
  }) async {
    if (eventError case final error?) throw error;
    calls.add('event($name)');
  }

  @override
  Future<void> logScreenView({
    String? screenClass,
    String? screenName,
    Map<String, Object>? parameters,
    AnalyticsCallOptions? callOptions,
  }) async => calls.add('screen($screenName, class $screenClass)');

  @override
  Future<void> logTransaction(String transactionId) async {
    if (transactionError case final error?) throw error;
    calls.add('sale($transactionId)');
  }
}

void main() {
  // Firebase is never initialized in unit tests, as in an isolate that never
  // initializes it (the WorkManager OCR worker). Every path must stay silent
  // there and never throw, before and after the startup decision.
  test('without Firebase the service stays silent and never throws', () async {
    final service = AnalyticsService.instance;

    for (final configure in [
      () {},
      () => service.configure(isSynthetic: true, installSource: 'sideload'),
    ]) {
      configure();
      expect(
        () => service.logEvent('book_imported', {'format': 'cbz'}),
        returnsNormally,
      );
      expect(() => service.logScreen('library'), returnsNormally);
      expect(() => service.setUserProperty('reader', 'manga'), returnsNormally);
      await expectLater(service.applyToFirebase(), completes);
    }
  });

  group('an install that reports', () {
    late _FakeAnalytics firebase;
    late AnalyticsService service;

    setUp(() {
      firebase = _FakeAnalytics();
      service = AnalyticsService.forTesting(
        reports: true,
        readFirebase: () => firebase,
      );
    });

    test('keeps what is reported before Firebase is ready, in order', () async {
      service.setUserProperty('app_language', 'ja');
      service.logScreen('library');
      service.logEvent('install_state');
      await pumpEventQueue();
      expect(firebase.calls, isEmpty, reason: 'collection is still off');

      await service.applyToFirebase();
      service.logScreen('reader');
      await pumpEventQueue();

      expect(firebase.calls, [
        'enabled(true)',
        'property(install_source, null)',
        'property(app_language, ja)',
        'screen(library, class library)',
        'event(install_state)',
        'screen(reader, class reader)',
      ]);

      // iOS boots a second time in one process after a full restore.
      await service.applyToFirebase();
      await pumpEventQueue();
      expect(firebase.calls.where((c) => c.startsWith('screen')), hasLength(2));
    });

    test('a call that fails does not stop the ones behind it', () async {
      firebase.eventError = StateError('boom');
      service.logEvent('install_state');
      service.logScreen('library');

      await service.applyToFirebase();
      await pumpEventQueue();

      expect(firebase.calls.last, 'screen(library, class library)');
    });

    test('a sale that cannot be reported tells the caller', () async {
      await service.applyToFirebase();

      firebase.transactionError = StateError('Transaction not found');
      await expectLater(service.logAppStoreSale('42'), throwsStateError);

      firebase.transactionError = null;
      await service.logAppStoreSale('43');
      expect(firebase.calls.last, 'sale(43)');
    });

    test('reports nothing when collection cannot be turned on', () async {
      firebase.enableError = StateError('boom');
      service.logScreen('library');

      await expectLater(service.applyToFirebase(), throwsStateError);
      service.logScreen('reader');
      await pumpEventQueue();

      expect(firebase.calls, ['enabled(true)']);
    });
  });

  test('an install that does not report only turns collection off', () async {
    final firebase = _FakeAnalytics();
    final service = AnalyticsService.forTesting(
      reports: false,
      readFirebase: () => firebase,
    );
    service.logScreen('library');
    service.setUserProperty('app_language', 'ja');
    await service.logAppStoreSale('42');

    await service.applyToFirebase();
    service.logEvent('book_imported');
    await pumpEventQueue();

    expect(firebase.calls, ['enabled(false)']);
  });
}
