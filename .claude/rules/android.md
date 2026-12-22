---
paths:
  - "android/**"
  - "packages/*/android/**"
  - "scripts/verify_native_libs.py"
---

# Android / native

- **Runtime permissions**: never request one from a Flutter plugin. `ankidroid_for_flutter` force-unwraps its pending result on every `onRequestPermissionsResult`, so any foreign permission callback crashes the app. Request through `FullBackupJobBridge`: `MainActivity.onRequestPermissionsResult` answers its request code before `super` fans the result out to plugins. On-device OCR's notification prompt goes this way.
- **Release builds are R8-minified**; debug builds and integration tests never shrink.
  - A library whose Java classes are constructed from JNI needs consumer keep rules, or release crashes where debug works (`packages/local_manga_ocr/android/consumer-rules.pro`).
  - AGP 9's R8 drops a constructor that only reflection calls unless a keep rule names that constructor. Room's databases needed one in `android/app/proguard-rules.pro`: WorkManager's crashed every launch.
  - After moving Flutter or AGP, install a release APK on an emulator and open it.
- **AGP 9** (Gradle 9.5, Kotlin 2.4): the compile classpath is no longer raised to the runtime versions, so a library the app's Kotlin calls is declared in `android/app/build.gradle.kts` (androidx.core for `WindowCompat.enableEdgeToEdge`). `android.r8.proguardAndroidTxt.disallowed=false` in `android/gradle.properties` is only for flutter_inappwebview_android 1.1.3, which still names `proguard-android.txt`; drop it when that plugin moves on.
- **`libc++_shared.so` workaround**: `mecab_for_flutter`'s native_assets hook fails on GitHub-hosted runners, so the lib is bundled by hand through a `jniLibs` source set in `android/app/build.gradle.kts` (search `bundledLibCppSharedJniLibsDir`; AGP 9 takes it as a `File`, not a `Provider`). **Do not remove** it without verifying that CI Android builds still link.
- **Firebase**: `lib/firebase_options.dart` and `android/app/google-services.json` (required for local builds) are committed.
