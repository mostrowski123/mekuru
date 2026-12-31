import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_platform_interface/in_app_purchase_platform_interface.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';
import 'package:in_app_purchase_storekit/store_kit_2_wrappers.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/features/manga/data/services/ocr_billing_client.dart';
import 'package:mekuru/features/manga/data/services/ocr_store_service.dart';

const _playEntitlementKey = 'ocr.play_entitlement';

GooglePlayPurchaseDetails _purchase({
  required String productId,
  required PurchaseStateWrapper purchaseState,
  PurchaseStatus status = PurchaseStatus.purchased,
  bool pendingComplete = false,
}) {
  return GooglePlayPurchaseDetails(
    purchaseID: 'order-1',
    productID: productId,
    verificationData: PurchaseVerificationData(
      localVerificationData: '{}',
      serverVerificationData: 'token-1',
      source: 'google_play',
    ),
    transactionDate: '0',
    billingClientPurchase: PurchaseWrapper(
      orderId: 'order-1',
      packageName: 'moe.matthew.mekuru',
      purchaseTime: 0,
      purchaseToken: 'token-1',
      signature: 'sig',
      products: <String>[productId],
      isAutoRenewing: false,
      originalJson: '{}',
      isAcknowledged: false,
      purchaseState: purchaseState,
    ),
    status: status,
  )..pendingCompletePurchase = pendingComplete;
}

/// An owned, paid, not-yet-acknowledged pro purchase as the purchase stream
/// delivers it after a live buy.
GooglePlayPurchaseDetails _ownedProPurchase({bool pendingComplete = true}) =>
    _purchase(
      productId: proUnlockProductId,
      purchaseState: PurchaseStateWrapper.purchased,
      pendingComplete: pendingComplete,
    );

/// What the Android plugin emits when the Play sheet closes without a
/// purchase: no product ID, only a status.
PurchaseDetails _noPurchaseUpdate(PurchaseStatus status) => PurchaseDetails(
  purchaseID: '',
  productID: '',
  status: status,
  transactionDate: null,
  verificationData: PurchaseVerificationData(
    localVerificationData: '',
    serverVerificationData: '',
    source: 'google_play',
  ),
);

/// The credit-consumable twin of [_ownedProPurchase].
GooglePlayPurchaseDetails _creditPurchase({bool pendingComplete = true}) =>
    _purchase(
      productId: ocrCredit500ProductId,
      purchaseState: PurchaseStateWrapper.purchased,
      pendingComplete: pendingComplete,
    );

const _revokedJson =
    '{"productId":"pro_unlock_v1","revocationDate":1758300000000}';
const _paidJson = '{"productId":"pro_unlock_v1"}';

SK2Transaction _appStoreTransaction({
  String productId = proUnlockProductId,
  String json = _paidJson,
}) => SK2Transaction(
  id: '1',
  originalId: '1',
  productId: productId,
  purchaseDate: '2026-09-20',
  appAccountToken: null,
  jsonRepresentation: json,
);

SK2PurchaseDetails _appStorePurchase({
  PurchaseStatus status = PurchaseStatus.purchased,
  String json = _paidJson,
}) => SK2PurchaseDetails(
  productID: proUnlockProductId,
  purchaseID: '1',
  verificationData: PurchaseVerificationData(
    localVerificationData: json,
    serverVerificationData: 'jws',
    source: 'app_store',
  ),
  transactionDate: '2026-09-20',
  status: status,
);

class _FakeStatusStorage implements OcrBillingStatusStorage {
  final Map<String, String> values = {};

  @override
  Future<String?> read({required String key}) async => values[key];

  @override
  Future<void> write({required String key, required String value}) async {
    values[key] = value;
  }

  @override
  Future<void> delete({required String key}) async {
    values.remove(key);
  }
}

class _FakeAndroidAddition implements InAppPurchaseAndroidPlatformAddition {
  QueryPurchaseDetailsResponse Function() onQueryPastPurchases = () =>
      QueryPurchaseDetailsResponse(pastPurchases: const []);
  int queryPastPurchasesCalls = 0;

  @override
  Future<QueryPurchaseDetailsResponse> queryPastPurchases({
    String? applicationUserName,
  }) async {
    queryPastPurchasesCalls++;
    return onQueryPastPurchases();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('$invocation');
}

class _FakeInAppPurchase implements InAppPurchase {
  _FakeInAppPurchase(this.callLog);

  final List<String> callLog;
  final _FakeAndroidAddition addition = _FakeAndroidAddition();
  // Broadcast to match the real purchaseStream (and so close() cannot hang
  // when a test never subscribed).
  final StreamController<List<PurchaseDetails>> purchaseUpdates =
      StreamController<List<PurchaseDetails>>.broadcast();

  bool available = true;
  Object? isAvailableError;
  int isAvailableCalls = 0;
  bool buyStarts = true;
  FutureOr<void> Function(PurchaseParam param)? onBuy;
  Object? completePurchaseError;

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => purchaseUpdates.stream;

  @override
  Future<bool> isAvailable() async {
    isAvailableCalls++;
    final error = isAvailableError;
    if (error != null) throw error;
    return available;
  }

  @override
  Future<ProductDetailsResponse> queryProductDetails(
    Set<String> identifiers,
  ) async {
    return ProductDetailsResponse(
      productDetails: [
        for (final id in identifiers)
          ProductDetails(
            id: id,
            title: id,
            description: id,
            price: '¥500',
            rawPrice: 500,
            currencyCode: 'JPY',
          ),
      ],
      notFoundIDs: const [],
    );
  }

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async {
    callLog.add('buy(${purchaseParam.productDetails.id})');
    await onBuy?.call(purchaseParam);
    return buyStarts;
  }

  @override
  Future<bool> buyConsumable({
    required PurchaseParam purchaseParam,
    bool autoConsume = true,
  }) async {
    callLog.add('buy(${purchaseParam.productDetails.id})');
    await onBuy?.call(purchaseParam);
    return buyStarts;
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async {
    callLog.add('completePurchase(${purchase.productID})');
    final error = completePurchaseError;
    if (error != null) throw error;
  }

  @override
  T getPlatformAddition<T extends InAppPurchasePlatformAddition?>() =>
      addition as T;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('$invocation');
}

/// Extends the real client (composition, storage, preloaded-snapshot updates
/// all stay real) but records the money-relevant calls and stubs out the two
/// network methods.
class _RecordingBillingClient extends OcrBillingClient {
  _RecordingBillingClient({
    required this.callLog,
    required OcrBillingStatusStorage storage,
    required String? Function() readUid,
  }) : super(
         statusStorage: storage,
         readCurrentUid: readUid,
         ensureFirebaseApp: () async {},
       );

  final List<String> callLog;
  Object? verifyError;
  Object? refreshError;
  Object? setPlayEntitlementError;

  @override
  Future<void> setPlayEntitlement(bool owned, {required String reason}) async {
    callLog.add('setPlayEntitlement($owned)');
    final error = setPlayEntitlementError;
    if (error != null) throw error;
    await super.setPlayEntitlement(owned, reason: reason);
  }

  @override
  Future<PurchaseGrantResult> verifyAndroidPurchase({
    required String productId,
    required String purchaseToken,
    String? orderId,
    bool isRestore = false,
  }) async {
    callLog.add('verify($productId, isRestore: $isRestore)');
    final error = verifyError;
    if (error != null) throw error;
    return PurchaseGrantResult(
      ocrUnlocked: true,
      creditBalance: 0,
      grantedCredits: ocrCreditProductIds.contains(productId) ? 500 : 0,
    );
  }

  @override
  Future<OcrBillingStatus?> refreshStatusIfAuthenticated({
    bool forceRefresh = false,
  }) async {
    final error = refreshError;
    if (error != null) throw error;
    return null;
  }
}

class _Harness {
  _Harness() : storage = _FakeStatusStorage() {
    iap = _FakeInAppPurchase(callLog);
    billing = _RecordingBillingClient(
      callLog: callLog,
      storage: storage,
      readUid: () => uid,
    );
    service = OcrStoreService.forTesting(
      inAppPurchase: iap,
      billingClient: billing,
      appStoreTransactions: () async {
        callLog.add('appStoreTransactions');
        final error = appStoreTransactionsError;
        if (error != null) throw error;
        return appStoreTransactions;
      },
      appStoreSync: () async {
        callLog.add('appStoreSync');
        final error = appStoreSyncError;
        if (error != null) throw error;
      },
    );
  }

  List<SK2Transaction> appStoreTransactions = [];
  Object? appStoreTransactionsError;
  Object? appStoreSyncError;

  String? uid;
  final List<String> callLog = [];
  final _FakeStatusStorage storage;
  late final _FakeInAppPurchase iap;
  late final _RecordingBillingClient billing;
  late final OcrStoreService service;

  bool get hasEntitlement => storage.values[_playEntitlementKey] == '1';

  Iterable<String> get verifyCalls =>
      callLog.where((c) => c.startsWith('verify('));

  Iterable<String> get acknowledgeCalls =>
      callLog.where((c) => c.startsWith('completePurchase('));

  /// Starts a live purchase and delivers [update] through the purchase
  /// stream, the way Google Play does after the payment sheet closes; with
  /// [beforeBuyReturns], delivered before the buy call returns, the way
  /// StoreKit 2 does.
  Future<PurchaseGrantResult> buyAndDeliver(
    String productId,
    PurchaseDetails update, {
    bool beforeBuyReturns = false,
  }) {
    iap.onBuy = (_) async {
      iap.purchaseUpdates.add([update]);
      if (beforeBuyReturns) await pumpEventQueue();
    };
    return service.purchaseProduct(productId);
  }

  /// Makes the owned-purchases query report exactly [purchases].
  void playOwns(List<GooglePlayPurchaseDetails> purchases) {
    iap.addition.onQueryPastPurchases = () =>
        QueryPurchaseDetailsResponse(pastPurchases: purchases);
  }

  void playQueryFails() {
    iap.addition.onQueryPastPurchases = () => QueryPurchaseDetailsResponse(
      pastPurchases: const [],
      error: IAPError(
        source: 'google_play',
        code: 'query_failed',
        message: 'boom',
      ),
    );
  }

  Future<void> dispose() async {
    await service.dispose();
    await iap.purchaseUpdates.close();
    billing.dispose();
  }
}

void main() {
  group('isOwnedPlayPurchase', () {
    test('true for a Play purchase in the PURCHASED state', () {
      final details = _purchase(
        productId: proUnlockProductId,
        purchaseState: PurchaseStateWrapper.purchased,
      );
      expect(isOwnedPlayPurchase(details), isTrue);
    });

    test('false for a pending purchase even when the plugin reports it as '
        'restored', () {
      // The plugin's restore path rewrites status to `restored` for every
      // past purchase, including pending slow payments. Granting one would
      // hand out Pro before the money arrives.
      final details = _purchase(
        productId: proUnlockProductId,
        purchaseState: PurchaseStateWrapper.pending,
        status: PurchaseStatus.restored,
      );
      expect(isOwnedPlayPurchase(details), isFalse);
    });
  });

  group('proOwnershipFrom', () {
    test('null when the owned-purchases query failed', () {
      final response = QueryPurchaseDetailsResponse(
        pastPurchases: const [],
        error: IAPError(
          source: 'google_play',
          code: 'query_failed',
          message: 'boom',
        ),
      );
      expect(proOwnershipFrom(response), isNull);
    });

    test('false on a successful query that does not contain the pro SKU', () {
      final response = QueryPurchaseDetailsResponse(
        pastPurchases: [
          _purchase(
            productId: ocrCredit500ProductId,
            purchaseState: PurchaseStateWrapper.purchased,
          ),
        ],
      );
      expect(proOwnershipFrom(response), isFalse);
    });

    test('true when the pro SKU is owned', () {
      final response = QueryPurchaseDetailsResponse(
        pastPurchases: [
          _purchase(
            productId: proUnlockProductId,
            purchaseState: PurchaseStateWrapper.purchased,
          ),
        ],
      );
      expect(proOwnershipFrom(response), isTrue);
    });

    test('false when the pro SKU is present but still pending', () {
      final response = QueryPurchaseDetailsResponse(
        pastPurchases: [
          _purchase(
            productId: proUnlockProductId,
            purchaseState: PurchaseStateWrapper.pending,
            status: PurchaseStatus.restored,
          ),
        ],
      );
      expect(proOwnershipFrom(response), isFalse);
    });
  });

  group('App Store ownership', () {
    test('a transaction is revoked only when its JSON says so', () {
      expect(isRevokedAppStoreTransaction(_revokedJson), isTrue);
      expect(isRevokedAppStoreTransaction(_paidJson), isFalse);
      expect(isRevokedAppStoreTransaction(null), isFalse);
      expect(isRevokedAppStoreTransaction(''), isFalse);
      expect(isRevokedAppStoreTransaction('not json'), isFalse);
    });

    test('a purchased or restored transaction is owned, a refund is not', () {
      expect(isOwnedAppStorePurchase(_appStorePurchase()), isTrue);
      expect(
        isOwnedAppStorePurchase(
          _appStorePurchase(status: PurchaseStatus.restored),
        ),
        isTrue,
      );
      // The plugin reports a refund notice as `purchased`.
      expect(
        isOwnedAppStorePurchase(_appStorePurchase(json: _revokedJson)),
        isFalse,
      );
      expect(
        isOwnedAppStorePurchase(
          _appStorePurchase(status: PurchaseStatus.pending),
        ),
        isFalse,
      );
      expect(isOwnedAppStorePurchase(_ownedProPurchase()), isFalse);
    });

    test('Pro is owned when any Pro transaction is not revoked', () {
      expect(ownsProInAppStore(const []), isFalse);
      expect(ownsProInAppStore([_appStoreTransaction()]), isTrue);
      expect(
        ownsProInAppStore([_appStoreTransaction(json: _revokedJson)]),
        isFalse,
      );
      expect(
        ownsProInAppStore([
          _appStoreTransaction(json: _revokedJson),
          _appStoreTransaction(),
        ]),
        isTrue,
      );
      expect(
        ownsProInAppStore([_appStoreTransaction(productId: 'other')]),
        isFalse,
      );
    });
  });

  // Firebase's link with Google Play records Android sales; one reported from
  // the app as well would count twice.
  test('a Google Play purchase is not reported as a sale', () async {
    final sales = <String>[];
    usageSaleSinkOverride = sales.add;
    final h = _Harness();
    addTearDown(() async {
      usageSaleSinkOverride = null;
      await h.dispose();
      PreloadedProEntitlement.setInitialSnapshot(null);
    });

    await h.buyAndDeliver(proUnlockProductId, _ownedProPurchase());
    await pumpEventQueue();

    expect(h.hasEntitlement, isTrue);
    expect(sales, isEmpty);
  });

  group('OcrStoreService on iOS', () {
    late _Harness h;

    setUp(() {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      h = _Harness();
    });

    tearDown(() async {
      debugDefaultTargetPlatformOverride = null;
      await h.dispose();
      PreloadedProEntitlement.setInitialSnapshot(null);
    });

    test('the startup sync grants Pro from an App Store transaction', () async {
      h.appStoreTransactions = [_appStoreTransaction()];

      await h.service.syncOwnedPurchases();

      expect(h.hasEntitlement, isTrue);
      expect(h.iap.addition.queryPastPurchasesCalls, 0);
      expect(h.callLog, isNot(contains('appStoreSync')));
    });

    test(
      'a restore nobody asked for never opens the Apple Account prompt',
      () async {
        h.appStoreTransactions = [_appStoreTransaction()];

        await h.service.restorePurchasesUnprompted();

        expect(h.hasEntitlement, isTrue);
        expect(h.callLog, isNot(contains('appStoreSync')));
      },
    );

    test(
      'a sync that finds only a refunded Pro clears the entitlement',
      () async {
        h.appStoreTransactions = [_appStoreTransaction()];
        await h.service.syncOwnedPurchases();
        expect(h.hasEntitlement, isTrue);

        h.appStoreTransactions = [_appStoreTransaction(json: _revokedJson)];
        await h.service.syncOwnedPurchases();

        expect(h.hasEntitlement, isFalse);
      },
    );

    test('a failed transaction query leaves the entitlement alone', () async {
      h.appStoreTransactions = [_appStoreTransaction()];
      await h.service.syncOwnedPurchases();

      h.appStoreTransactionsError = PlatformException(code: 'boom');
      await h.service.syncOwnedPurchases();

      expect(h.hasEntitlement, isTrue);
    });

    test('a live purchase grants, finishes, and never calls the Play '
        'verify endpoint', () async {
      h.uid = 'signed-in';

      final result = await h.buyAndDeliver(
        proUnlockProductId,
        _appStorePurchase(),
      );

      expect(result.ocrUnlocked, isTrue);
      expect(h.hasEntitlement, isTrue);
      expect(h.acknowledgeCalls, hasLength(1));
      expect(h.verifyCalls, isEmpty);
      expect(
        h.callLog.indexOf('setPlayEntitlement(true)'),
        lessThan(h.callLog.indexOf('completePurchase($proUnlockProductId)')),
      );
    });

    group('sales reported to Firebase Analytics', () {
      late List<String> sales;

      setUp(() {
        sales = [];
        usageSaleSinkOverride = sales.add;
      });

      tearDown(() => usageSaleSinkOverride = null);

      /// An update StoreKit sends by itself, with no sheet open.
      Future<void> deliver(PurchaseDetails update) async {
        await h.service.initialize();
        h.iap.purchaseUpdates.add([update]);
        await pumpEventQueue();
      }

      test('a purchase counts once, and its later restore does not', () async {
        await h.buyAndDeliver(proUnlockProductId, _appStorePurchase());
        await pumpEventQueue();
        expect(sales, ['1']);

        await deliver(_appStorePurchase(status: PurchaseStatus.restored));
        expect(sales, ['1']);
      });

      test('a purchase approved later (Ask to Buy) counts once', () async {
        await expectLater(
          h.buyAndDeliver(
            proUnlockProductId,
            _appStorePurchase(status: PurchaseStatus.pending),
          ),
          throwsA(isA<OcrBillingException>()),
        );
        expect(sales, isEmpty);

        await deliver(_appStorePurchase());
        await deliver(_appStorePurchase());
        expect(sales, ['1']);
      });

      test('a purchase made on another device grants Pro but does not '
          'count', () async {
        await deliver(_appStorePurchase());
        expect(h.hasEntitlement, isTrue);
        expect(sales, isEmpty);
      });

      for (final (what, json) in [
        ('a refund', _revokedJson),
        ('a sandbox purchase', '{"environment":"Sandbox"}'),
        (
          'a Family Sharing copy',
          '{"environment":"Production","inAppOwnershipType":"FAMILY_SHARED"}',
        ),
      ]) {
        test('$what does not count', () async {
          h.iap.onBuy = (_) =>
              h.iap.purchaseUpdates.add([_appStorePurchase(json: json)]);
          unawaited(
            h.service
                .purchaseProduct(proUnlockProductId)
                .then<void>((_) {}, onError: (_) {}),
          );
          await pumpEventQueue();
          expect(h.acknowledgeCalls, hasLength(1));
          expect(sales, isEmpty);
        });
      }

      test('a purchase StoreKit sends again, because it could not be '
          'finished, counts once', () async {
        h.iap.completePurchaseError = StateError('boom');
        await h.buyAndDeliver(proUnlockProductId, _appStorePurchase());

        h.iap.completePurchaseError = null;
        await deliver(_appStorePurchase());
        expect(sales, ['1']);
      });

      test('a failed report leaves the buyer with Pro', () async {
        usageSaleSinkOverride = (_) => throw StateError('boom');
        final result = await h.buyAndDeliver(
          proUnlockProductId,
          _appStorePurchase(),
        );
        expect(result.ocrUnlocked, isTrue);
        expect(h.hasEntitlement, isTrue);
      });
    });

    for (final (status, code) in [
      (PurchaseStatus.canceled, 'purchase_cancelled'),
      (PurchaseStatus.pending, 'purchase_pending'),
    ]) {
      test('a ${status.name} purchase reaches the buyer with $code and is '
          'never an uncaught error (MEKURU-3A)', () async {
        await expectLater(
          h.buyAndDeliver(
            proUnlockProductId,
            _appStorePurchase(status: status),
            beforeBuyReturns: true,
          ),
          throwsA(
            isA<OcrBillingException>().having((e) => e.code, 'code', code),
          ),
        );
      });
    }

    test(
      'a refund notice is finished and takes Pro away, not granted',
      () async {
        h.appStoreTransactions = [_appStoreTransaction()];
        await h.service.syncOwnedPurchases();
        expect(h.hasEntitlement, isTrue);

        h.appStoreTransactions = [_appStoreTransaction(json: _revokedJson)];
        h.iap.purchaseUpdates.add([_appStorePurchase(json: _revokedJson)]);
        await pumpEventQueue();

        expect(h.hasEntitlement, isFalse);
        expect(h.acknowledgeCalls, hasLength(1));
      },
    );

    test('restore syncs with the App Store first, and survives a cancelled '
        'sign-in', () async {
      h.appStoreTransactions = [_appStoreTransaction()];
      h.appStoreSyncError = PlatformException(code: 'cancelled');

      final status = await h.service.restorePurchases();

      expect(status.ocrUnlocked, isTrue);
      expect(
        h.callLog.indexOf('appStoreSync'),
        lessThan(h.callLog.indexOf('appStoreTransactions')),
      );
    });
  });

  group('OcrStoreService orchestration', () {
    late _Harness h;

    setUp(() {
      h = _Harness();
    });

    tearDown(() async {
      await h.dispose();
      PreloadedProEntitlement.setInitialSnapshot(null);
    });

    group('initialize', () {
      test('a billing channel error means unavailable, not a crash', () async {
        h.iap.isAvailableError = PlatformException(code: 'channel-error');

        await h.service.initialize();

        expect(h.service.isStoreAvailable, isFalse);

        // The startup warmup must also stay a no-op instead of surfacing the
        // channel error (MEKURU-18).
        await h.service.syncOwnedPurchases();
        expect(h.iap.addition.queryPastPurchasesCalls, 0);
      });

      test('concurrent initialize calls share a single probe', () async {
        await Future.wait([h.service.initialize(), h.service.initialize()]);

        expect(h.iap.isAvailableCalls, 1);
      });

      test(
        'an unavailable store is re-probed on the next initialize',
        () async {
          h.iap.available = false;
          await h.service.initialize();
          expect(h.service.isStoreAvailable, isFalse);

          h.iap.available = true;
          await h.service.initialize();
          expect(h.service.isStoreAvailable, isTrue);
          expect(h.iap.isAvailableCalls, 2);
        },
      );
    });

    group('purchaseProduct (pro unlock)', () {
      test(
        'grants, then acknowledges, then verifies for a signed-in buyer',
        () async {
          h.uid = 'user-1';

          final result = await h.buyAndDeliver(
            proUnlockProductId,
            _ownedProPurchase(),
          );

          expect(result.ocrUnlocked, isTrue);
          expect(h.hasEntitlement, isTrue);
          // The order is structural: nothing fallible may precede the
          // acknowledge, and the server verify always comes last.
          expect(
            h.callLog,
            containsAllInOrder([
              'buy($proUnlockProductId)',
              'setPlayEntitlement(true)',
              'completePurchase($proUnlockProductId)',
              'verify($proUnlockProductId, isRestore: false)',
            ]),
          );
        },
      );

      test('grants without any server call when nobody is signed in', () async {
        final result = await h.buyAndDeliver(
          proUnlockProductId,
          _ownedProPurchase(),
        );

        expect(result.ocrUnlocked, isTrue);
        expect(h.hasEntitlement, isTrue);
        expect(h.verifyCalls, isEmpty);
      });

      test(
        'a failed acknowledge does not fail the purchase — the unlock is '
        'already durable and the next owned-purchases sync retries',
        () async {
          h.iap.completePurchaseError = PlatformException(code: 'boom');

          final result = await h.buyAndDeliver(
            proUnlockProductId,
            _ownedProPurchase(),
          );

          expect(result.ocrUnlocked, isTrue);
          expect(h.hasEntitlement, isTrue);
        },
      );

      test('an unexpected delivery failure surfaces to the buyer instead of '
          'hanging the purchase', () async {
        // Arm the failure only after the pre-purchase sync so it hits the
        // purchase-stream delivery path.
        h.iap.onBuy = (_) {
          h.billing.setPlayEntitlementError = StateError('storage exploded');
          h.iap.purchaseUpdates.add([_ownedProPurchase()]);
        };

        await expectLater(
          h.service.purchaseProduct(proUnlockProductId),
          throwsA(isA<OcrBillingException>()),
        );
      });

      test('short-circuits without a payment sheet when the Play account '
          'already owns pro', () async {
        // Pre-purchase sync self-heals the entitlement from Play ownership.
        h.playOwns([_ownedProPurchase(pendingComplete: false)]);

        final result = await h.service.purchaseProduct(proUnlockProductId);

        expect(result.ocrUnlocked, isTrue);
        expect(h.hasEntitlement, isTrue);
        expect(h.callLog.where((c) => c.startsWith('buy(')), isEmpty);
      });

      test('a pending slow payment neither grants nor acknowledges', () async {
        final pending = _purchase(
          productId: proUnlockProductId,
          purchaseState: PurchaseStateWrapper.pending,
          status: PurchaseStatus.pending,
        );

        await expectLater(
          h.buyAndDeliver(proUnlockProductId, pending),
          throwsA(
            isA<OcrBillingException>().having(
              (e) => e.code,
              'code',
              'purchase_pending',
            ),
          ),
        );
        expect(h.hasEntitlement, isFalse);
        expect(h.acknowledgeCalls, isEmpty);
      });

      test(
        'a cancelled purchase is completed for cleanup but never granted',
        () async {
          final cancelled = _purchase(
            productId: proUnlockProductId,
            purchaseState: PurchaseStateWrapper.unspecified_state,
            status: PurchaseStatus.canceled,
            pendingComplete: true,
          );

          await expectLater(
            h.buyAndDeliver(proUnlockProductId, cancelled),
            throwsA(
              isA<OcrBillingException>().having(
                (e) => e.code,
                'code',
                'purchase_cancelled',
              ),
            ),
          );
          expect(h.hasEntitlement, isFalse);
          expect(h.acknowledgeCalls, isNotEmpty);
          expect(h.callLog, isNot(contains('setPlayEntitlement(true)')));
        },
      );

      test(
        'a declined payment surfaces payment_declined and never grants',
        () async {
          final declined = _purchase(
            productId: proUnlockProductId,
            purchaseState: PurchaseStateWrapper.unspecified_state,
            status: PurchaseStatus.error,
            pendingComplete: true,
          );

          await expectLater(
            h.buyAndDeliver(proUnlockProductId, declined),
            throwsA(
              isA<OcrBillingException>().having(
                (e) => e.code,
                'code',
                'payment_declined',
              ),
            ),
          );
          expect(h.hasEntitlement, isFalse);
        },
      );

      for (final (status, code) in [
        (PurchaseStatus.canceled, 'purchase_cancelled'),
        (PurchaseStatus.error, 'payment_declined'),
      ]) {
        test('a ${status.name} flow with no product answers the waiting buyer '
            'with $code', () async {
          await expectLater(
            h.buyAndDeliver(proUnlockProductId, _noPurchaseUpdate(status)),
            throwsA(
              isA<OcrBillingException>().having((e) => e.code, 'code', code),
            ),
          );
          expect(h.hasEntitlement, isFalse);
        }, timeout: const Timeout(Duration(seconds: 5)));
      }

      group('ITEM_ALREADY_OWNED from a stale Play purchase cache', () {
        // What the plugin emits when Play answers the purchase with
        // ITEM_ALREADY_OWNED: no purchase, the response code as the message.
        PurchaseDetails alreadyOwned() =>
            _noPurchaseUpdate(PurchaseStatus.error)
              ..error = IAPError(
                source: 'google_play',
                code: 'purchase_error',
                message: BillingResponse.itemAlreadyOwned.toString(),
              );

        final logs = <String, Map<String, Object?>>{};

        setUp(() {
          logs.clear();
          usageLogSinkOverride = (message, attributes, {required isWarning}) =>
              logs[message] = {
                for (final e in attributes.entries) e.key: e.value.value,
              };
          usageAnalyticsSinkOverride = (name, parameters) {};
        });

        tearDown(() {
          usageLogSinkOverride = null;
          usageAnalyticsSinkOverride = null;
        });

        test('queries Play again and unlocks the waiting buyer', () async {
          // The owned-purchases query before the buy misses the purchase; the
          // error refreshes Play's cache, so the next query has it.
          h.iap.onBuy = (_) {
            h.playOwns([_ownedProPurchase(pendingComplete: false)]);
            h.iap.purchaseUpdates.add([alreadyOwned()]);
          };

          final result = await h.service.purchaseProduct(proUnlockProductId);

          expect(result.ocrUnlocked, isTrue);
          expect(h.hasEntitlement, isTrue);
          expect(logs['pro.already_owned'], containsPair('recovered', true));
          expect(
            logs['pro.entitlement_changed'],
            allOf(
              containsPair('owned', true),
              containsPair('reason', 'query_past:already_owned'),
            ),
          );
        }, timeout: const Timeout(Duration(seconds: 5)));

        test('asks for a restore when Play still does not list it', () async {
          await expectLater(
            h.buyAndDeliver(proUnlockProductId, alreadyOwned()),
            throwsA(
              isA<OcrBillingException>().having(
                (e) => e.code,
                'code',
                'already_owned',
              ),
            ),
          );
          expect(h.hasEntitlement, isFalse);
          expect(logs['pro.already_owned'], containsPair('recovered', false));
        }, timeout: const Timeout(Duration(seconds: 5)));
      });

      test('surfaces purchase_not_started when Play refuses to open the '
          'sheet', () async {
        h.iap.buyStarts = false;

        await expectLater(
          h.service.purchaseProduct(proUnlockProductId),
          throwsA(
            isA<OcrBillingException>().having(
              (e) => e.code,
              'code',
              'purchase_not_started',
            ),
          ),
        );
      });

      test('aborts before the payment sheet when the pre-purchase ownership '
          'query fails', () async {
        h.playQueryFails();

        await expectLater(
          h.service.purchaseProduct(proUnlockProductId),
          throwsA(
            isA<OcrBillingException>().having(
              (e) => e.code,
              'code',
              'restore_query_failed',
            ),
          ),
        );
        expect(h.callLog.where((c) => c.startsWith('buy(')), isEmpty);
      });
    });

    group('restorePurchases', () {
      test('unlocks from Play ownership alone with nobody signed in', () async {
        h.playOwns([_ownedProPurchase(pendingComplete: false)]);

        final status = await h.service.restorePurchases();

        expect(status.ocrUnlocked, isTrue);
        expect(h.hasEntitlement, isTrue);
        expect(h.verifyCalls, isEmpty);
      });

      test('verifies with isRestore for a signed-in user', () async {
        h.uid = 'user-1';
        h.playOwns([_ownedProPurchase(pendingComplete: false)]);

        final status = await h.service.restorePurchases();

        expect(status.ocrUnlocked, isTrue);
        expect(
          h.callLog,
          contains('verify($proUnlockProductId, isRestore: true)'),
        );
      });

      test('a failed server verify is non-fatal and cannot block the '
          'acknowledge that already happened', () async {
        h.uid = 'user-1';
        h.billing.verifyError = const OcrBillingException(500, 'server down');
        h.playOwns([_ownedProPurchase()]);

        final status = await h.service.restorePurchases();

        expect(status.ocrUnlocked, isTrue);
        expect(h.hasEntitlement, isTrue);
        expect(
          h.callLog,
          containsAllInOrder([
            'completePurchase($proUnlockProductId)',
            'verify($proUnlockProductId, isRestore: true)',
          ]),
        );
      });

      test('a failed server status refresh is non-fatal', () async {
        h.billing.refreshError = const OcrBillingException(500, 'server down');
        h.playOwns([_ownedProPurchase(pendingComplete: false)]);

        final status = await h.service.restorePurchases();

        expect(status.ocrUnlocked, isTrue);
      });

      test('reports locked when the account owns nothing', () async {
        final status = await h.service.restorePurchases();

        expect(status.ocrUnlocked, isFalse);
        expect(h.hasEntitlement, isFalse);
      });

      test('converges a refund: restoring on a refunded install relocks and '
          'clears the entitlement', () async {
        h.storage.values[_playEntitlementKey] = '1';

        final status = await h.service.restorePurchases();

        expect(status.ocrUnlocked, isFalse);
        expect(h.hasEntitlement, isFalse);
      });

      test('surfaces restore_query_failed and keeps the entitlement when the '
          'owned-purchases query fails', () async {
        h.storage.values[_playEntitlementKey] = '1';
        h.playQueryFails();

        await expectLater(
          h.service.restorePurchases(),
          throwsA(
            isA<OcrBillingException>().having(
              (e) => e.code,
              'code',
              'restore_query_failed',
            ),
          ),
        );
        // A failed query must never be treated as a refund.
        expect(h.hasEntitlement, isTrue);
      });
    });

    group('syncOwnedPurchases (startup warmup)', () {
      test('grants the entitlement for a legacy buyer without re-verifying '
          'on the server', () async {
        h.uid = 'user-1';
        h.playOwns([_ownedProPurchase(pendingComplete: false)]);

        await h.service.syncOwnedPurchases();

        expect(h.hasEntitlement, isTrue);
        // The passive startup sync must never re-POST a verify each launch.
        expect(h.verifyCalls, isEmpty);
      });

      test('converges a refund: a successful query without the SKU clears '
          'the entitlement', () async {
        h.storage.values[_playEntitlementKey] = '1';

        await h.service.syncOwnedPurchases();

        expect(h.hasEntitlement, isFalse);
      });

      test('a failed query leaves the stored entitlement untouched', () async {
        h.storage.values[_playEntitlementKey] = '1';
        h.playQueryFails();

        await h.service.syncOwnedPurchases();

        expect(h.hasEntitlement, isTrue);
      });

      test('a pending slow payment in the owned list neither grants nor '
          'acknowledges', () async {
        // The plugin rewrites pending past purchases to `restored`; the raw
        // Play purchaseState is the only trustworthy gate.
        h.playOwns([
          _purchase(
            productId: proUnlockProductId,
            purchaseState: PurchaseStateWrapper.pending,
            status: PurchaseStatus.restored,
            pendingComplete: true,
          ),
        ]);

        await h.service.syncOwnedPurchases();

        expect(h.hasEntitlement, isFalse);
        expect(h.acknowledgeCalls, isEmpty);
      });

      test('one failing delivery cannot starve the others', () async {
        // The credit purchase throws during its server verify; the pro
        // purchase that Play happens to list after it must still be granted.
        h.uid = 'user-1';
        h.billing.verifyError = const OcrBillingException(500, 'server down');
        h.playOwns([
          _creditPurchase(),
          _ownedProPurchase(pendingComplete: false),
        ]);

        await h.service.syncOwnedPurchases();

        expect(h.hasEntitlement, isTrue);
      });
    });

    group('credit purchases (dormant flow)', () {
      test('are never acknowledged without a signed-in user', () async {
        // Acknowledging a consumable without the server grant eats it.
        h.playOwns([_creditPurchase()]);

        await h.service.syncOwnedPurchases();

        expect(h.verifyCalls, isEmpty);
        expect(h.acknowledgeCalls, isEmpty);
      });

      test(
        'keep verify-then-acknowledge order for a signed-in buyer',
        () async {
          h.uid = 'user-1';

          final result = await h.buyAndDeliver(
            ocrCredit500ProductId,
            _creditPurchase(),
          );

          expect(result.grantedCredits, 500);
          expect(
            h.callLog,
            containsAllInOrder([
              'verify($ocrCredit500ProductId, isRestore: false)',
              'completePurchase($ocrCredit500ProductId)',
            ]),
          );
        },
      );

      test('a failed verify never acknowledges the consumable', () async {
        h.uid = 'user-1';
        h.billing.verifyError = const OcrBillingException(500, 'server down');

        await expectLater(
          h.buyAndDeliver(ocrCredit500ProductId, _creditPurchase()),
          throwsA(isA<OcrBillingException>()),
        );
        expect(h.acknowledgeCalls, isEmpty);
      });
    });

    group('purchase stream hygiene', () {
      test('ignores SKUs that are not ours', () async {
        await h.service.initialize();

        h.iap.purchaseUpdates.add([
          _purchase(
            productId: 'some_other_app_sku',
            purchaseState: PurchaseStateWrapper.purchased,
            pendingComplete: true,
          ),
        ]);
        await pumpEventQueue();

        expect(h.acknowledgeCalls, isEmpty);
        expect(h.hasEntitlement, isFalse);
      });

      test('a purchase that lands after the UI stopped waiting reaches '
          'onLateDelivery', () async {
        PurchaseGrantResult? late_;
        h.service.onLateDelivery = (result) => late_ = result;
        await h.service.initialize();

        h.iap.purchaseUpdates.add([_ownedProPurchase()]);
        await pumpEventQueue();

        expect(late_?.ocrUnlocked, isTrue);
        expect(h.hasEntitlement, isTrue);
      });
    });
  });
}
