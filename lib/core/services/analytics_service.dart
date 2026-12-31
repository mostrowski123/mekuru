import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../config/app_flavor.dart';

/// Thin wrapper around [FirebaseAnalytics] that reports only from installs
/// [configure] allowed. Firebase starts after the first frame, so what is
/// reported before then waits for [applyToFirebase].
class AnalyticsService {
  AnalyticsService._() : _readFirebase = _firebaseIfStarted;

  @visibleForTesting
  AnalyticsService.forTesting({
    required bool reports,
    required FirebaseAnalytics? Function() readFirebase,
  }) : _reports = reports,
       _readFirebase = readFirebase;

  static final AnalyticsService instance = AnalyticsService._();

  static FirebaseAnalytics? _firebaseIfStarted() =>
      Firebase.apps.isEmpty ? null : FirebaseAnalytics.instance;

  final FirebaseAnalytics? Function() _readFirebase;

  /// Completes once collection is on, since the native SDK drops anything sent
  /// before, or with null if Firebase could not start.
  final _ready = Completer<FirebaseAnalytics?>();

  // Off until configured, so an isolate that never configures (the
  // WorkManager OCR worker, unit tests) reports nothing.
  bool _reports = false;
  String? _installSource;

  /// Decides at startup whether this install reports to Firebase Analytics,
  /// and the `install_source` it reports under.
  ///
  /// Only release builds the release workflows made ([kIsOfficialBuild]),
  /// on real devices, report. Gating here rather than at each call site also
  /// covers callers that reach for [logEvent] directly instead of going
  /// through `usage_telemetry.dart`.
  void configure({required bool isSynthetic, required String installSource}) {
    _reports = kReleaseMode && kIsOfficialBuild && !isSynthetic;
    _installSource = installSource;
  }

  /// Hands the [configure] decision to the native SDK, which also logs on
  /// its own (first_open, session_start, user_engagement).
  ///
  /// Writes `false` as well as `true`: the native SDK keeps the flag across
  /// launches, so it is written on every launch. Until it first runs, the
  /// native default (off, from AndroidManifest.xml and Info.plist) holds.
  ///
  /// Then lets through what was reported while Firebase was starting. If it
  /// could not start, this launch reports nothing.
  Future<void> applyToFirebase() async {
    FirebaseAnalytics? ready;
    try {
      final analytics = _readFirebase();
      if (analytics == null) return;
      await analytics.setAnalyticsCollectionEnabled(_reports);
      if (!_reports) return;
      await analytics.setUserProperty(
        name: 'install_source',
        value: _installSource,
      );
      ready = analytics;
    } finally {
      // iOS boots a second time in one process after a full restore.
      if (!_ready.isCompleted) _ready.complete(ready);
    }
  }

  /// Runs [call] now, or once Firebase is ready. Calls keep their order.
  Future<void> _send(
    Future<void> Function(FirebaseAnalytics analytics) call,
  ) async {
    if (!_reports) return;
    final analytics = await _ready.future;
    if (analytics != null) await call(analytics);
  }

  void logEvent(String name, [Map<String, Object>? parameters]) {
    _send(
      (analytics) => analytics.logEvent(name: name, parameters: parameters),
    ).ignore();
  }

  /// Reports [name] as the screen in view. It is sent as the class too: the
  /// reports group by class, and the default is the one native class every
  /// Flutter screen shares (`MainActivity`, `FlutterViewController`).
  void logScreen(String name) {
    _send(
      (analytics) =>
          analytics.logScreenView(screenName: name, screenClass: name),
    ).ignore();
  }

  /// Reports a paid App Store transaction, which becomes `in_app_purchase`
  /// with its price. iOS only: the SDK does not see StoreKit 2 purchases, and
  /// Google Play's reach Analytics through its link with Firebase.
  Future<void> logAppStoreSale(String transactionId) =>
      _send((analytics) => analytics.logTransaction(transactionId));

  /// Install-level segmentation (Firebase caps names at 24 chars and values
  /// at 36). Only enums and buckets — never identifiers.
  void setUserProperty(String name, String value) {
    _send(
      (analytics) => analytics.setUserProperty(name: name, value: value),
    ).ignore();
  }
}
