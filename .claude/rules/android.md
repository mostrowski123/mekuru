---
paths:
  - "android/**"
  - "packages/*/android/**"
  - "lib/features/dictionary/data/services/handwriting/**"
---

# Android

- **Only release builds are minified (R8)**, so debug builds and every CI test miss its crashes. After changing on-device OCR, handwriting (ML Kit) or a native library, or moving Flutter or AGP, open a release APK and use the feature (any keystore of your own will do for signing). Fixes are keep rules: `android/app/proguard-rules.pro`, or a plugin's `consumer-rules.pro`.
- The Gradle wrapper is not in the repo: Flutter writes it. To run the Kotlin tests, copy the commands from "Run Android unit tests" in `build-pr.yml`.
