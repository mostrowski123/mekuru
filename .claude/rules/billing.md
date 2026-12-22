---
paths:
  - "lib/features/manga/data/services/ocr_{store,billing,account}*.dart"
  - "lib/features/manga/presentation/services/ocr_purchase_flow.dart"
  - "lib/core/platform/ios_sandbox_refund.dart"
  - "lib/**/*pro_*.dart"
  - "functions/**"
  - "test/features/manga/data/services/ocr_store_service_test.dart"
---

# Pro and OCR billing

- **Ground truth on Android** is Google Play ownership of `pro_unlock_v1`, recorded client-side in the secure-storage key `ocr.play_entitlement`. Purchase and restore need no Google sign-in.
- **That key is cleared ONLY by a successful Play owned-purchases query that omits the SKU**, never on errors. For signed-out buyers that query is the only refund-revocation channel: the backend RTDN handler no-ops on tokens it never saw.
- **iOS** is a separate StoreKit purchase of `pro_unlock_v1`, with the same key and the same clearing rule. The StoreKit plugin reports a refund notice as `purchased`, so a transaction only counts as owned when its JSON has no `revocationDate` (`isOwnedAppStorePurchase`). Ownership comes from `SK2Transaction.transactions()`, not `restorePurchases()` (its reply races its events). No server verification on iOS yet.
- **Cloud OCR and credits** (dormant): the `billingApiV2` Cloud Function remains ground truth. Never bypass its token validation, and never acknowledge a credit consumable without the server grant.
- The testers' refund button on the Pro screen (`mekuru/sandbox_refund`) opens Apple's refund sheet only for a transaction whose environment is sandbox or Xcode. App Review also runs in the sandbox.
