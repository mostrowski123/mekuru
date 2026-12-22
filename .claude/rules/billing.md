---
paths:
  - "lib/features/manga/data/services/ocr_{store_service,billing_client}.dart"
  - "functions/src/**"
---

# Pro purchases

- **Android**: for a buyer who isn't signed in, the owned-purchases query is the only way a refund is noticed. The backend's refund handler ignores purchase tokens it never saw.
- **iOS**: ownership comes from `SK2Transaction.transactions()`, not from the plugin's `restorePurchases()`, whose reply races its events.
