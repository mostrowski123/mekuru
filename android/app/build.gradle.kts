import groovy.json.JsonSlurper
import java.io.File
import java.util.Properties

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val releaseKeystorePath = System.getenv("RELEASE_KEYSTORE_PATH")
val releaseKeystorePassword = System.getenv("RELEASE_KEYSTORE_PASSWORD")
val releaseKeyAlias = System.getenv("RELEASE_KEY_ALIAS")
val releaseKeyPassword = System.getenv("RELEASE_KEY_PASSWORD")

val releaseSigningConfigured =
    !releaseKeystorePath.isNullOrBlank() &&
    !releaseKeystorePassword.isNullOrBlank() &&
    !releaseKeyAlias.isNullOrBlank() &&
    !releaseKeyPassword.isNullOrBlank()

val isReleaseBuildRequested = gradle.startParameter.taskNames.any {
    it.contains("Release", ignoreCase = true)
}

val androidNdkVersion = flutter.ndkVersion

val libcxxAbiToNdkTriple = mapOf(
    "armeabi-v7a" to "arm-linux-androideabi",
    "arm64-v8a" to "aarch64-linux-android",
    "x86_64" to "x86_64-linux-android",
)

val mecabHookArchToAbi = mapOf(
    "arm" to "armeabi-v7a",
    "arm64" to "arm64-v8a",
    "x64" to "x86_64",
)

val mecabHookLibcxxAliases = mapOf(
    "armv7a-linux-androideabi" to "arm-linux-androideabi",
)

// `flutter run` builds one ABI and names it in -Ptarget-platform (comma-
// separated when more than one); a fat `flutter build` passes no property.
// The MeCab dart_build hook only leaves outputs for the ABIs actually built,
// so the bundling task below must scope its demands to this set — requiring
// all three unconditionally breaks every device-targeted release run.
val flutterTargetPlatformToAbi = mapOf(
    "android-arm" to "armeabi-v7a",
    "android-arm64" to "arm64-v8a",
    "android-x64" to "x86_64",
)

val requestedMecabAbis = (project.findProperty("target-platform") as? String)
    ?.split(",")
    ?.mapNotNull { flutterTargetPlatformToAbi[it.trim()] }
    ?.toSet()
    ?.takeUnless { it.isEmpty() }
    ?: mecabHookArchToAbi.values.toSet()

val flutterNativeAssetsJniLibsDir =
    rootProject.projectDir.parentFile.resolve("build/native_assets/android/jniLibs/lib")

// Dedicated, AGP-readable jniLibs source directory for libc++_shared.so. The
// directory we register here is wired into the `main` source set below, so
// AGP's merge*NativeLibs task includes whatever we drop in. We intentionally
// keep this separate from the legacy `flutterNativeAssetsJniLibsDir` (which
// is consumed only by the legacy `ensureBundledMecabNativeAssets` task and is
// not picked up by AGP).
val bundledLibCppSharedJniLibsDir =
    project.layout.buildDirectory.dir("flutter_bundled_libcxx_jniLibs")

val mecabHooksRunnerDir =
    rootProject.projectDir.parentFile.resolve(".dart_tool/hooks_runner/mecab_for_dart")

val mecabNativeAssetId = "package:mecab_for_dart/mecab_ffi_native.dart"

fun Project.resolveAndroidSdkDir(): File {
    val envSdkDir = sequenceOf("ANDROID_SDK_ROOT", "ANDROID_HOME")
        .mapNotNull { System.getenv(it) }
        .firstOrNull { it.isNotBlank() }
    if (envSdkDir != null) {
        return file(envSdkDir)
    }

    val localProperties = rootProject.file("local.properties")
    if (localProperties.exists()) {
        val properties = Properties().apply {
            localProperties.inputStream().use(::load)
        }
        val sdkDir = properties.getProperty("sdk.dir")?.takeIf { it.isNotBlank() }
        if (sdkDir != null) {
            return file(sdkDir)
        }
    }

    throw org.gradle.api.GradleException(
        "Android SDK directory not found. Set ANDROID_SDK_ROOT or sdk.dir in local.properties.",
    )
}

fun Project.resolveAndroidNdkSysrootLibDir(): File {
    val sdkDir = resolveAndroidSdkDir()
    val ndkDir = sdkDir.resolve("ndk").resolve(androidNdkVersion)
    val prebuiltDir = ndkDir.resolve("toolchains/llvm/prebuilt")
    return prebuiltDir.listFiles()
        ?.asSequence()
        ?.map { it.resolve("sysroot/usr/lib") }
        ?.firstOrNull(File::exists)
        ?: throw org.gradle.api.GradleException(
            "Could not locate the Android NDK sysroot in $prebuiltDir",
        )
}

fun Project.resolveInstalledAndroidNdkSysrootLibDirs(): List<File> {
    val ndkRootDir = resolveAndroidSdkDir().resolve("ndk")
    return ndkRootDir.listFiles()
        ?.asSequence()
        ?.filter(File::isDirectory)
        ?.flatMap { ndkDir ->
            val prebuiltDir = ndkDir.resolve("toolchains/llvm/prebuilt")
            prebuiltDir.listFiles()
                ?.asSequence()
                ?.map { it.resolve("sysroot/usr/lib") }
                ?: emptySequence()
        }
        ?.filter(File::exists)
        ?.toList()
        ?: emptyList()
}

val ensureMecabHookLibCppAliases by tasks.registering {
    inputs.property("mecabHookLibcxxAliases", mecabHookLibcxxAliases)
    inputs.property("libcxxAbiToNdkTriple", libcxxAbiToNdkTriple)

    doLast {
        val sysrootLibDirs = project.resolveInstalledAndroidNdkSysrootLibDirs()
        if (sysrootLibDirs.isEmpty()) {
            throw org.gradle.api.GradleException(
                "Could not locate any installed Android NDK sysroot directories under the Android SDK.",
            )
        }

        // Upstream mecab_for_dart expects the ARMv7 runtime under the clang target triple,
        // but some NDK installs only ship the actual file under arm-linux-androideabi.
        sysrootLibDirs.forEach { sysrootLibDir ->
            mecabHookLibcxxAliases.forEach { (expectedTriple, actualTriple) ->
                val expectedLib = sysrootLibDir.resolve(expectedTriple).resolve("libc++_shared.so")
                if (expectedLib.exists()) {
                    return@forEach
                }

                val actualLib = sysrootLibDir.resolve(actualTriple).resolve("libc++_shared.so")
                if (!actualLib.exists()) {
                    throw org.gradle.api.GradleException(
                        "Could not locate libc++_shared.so for $actualTriple at $actualLib",
                    )
                }

                expectedLib.parentFile.mkdirs()
                actualLib.copyTo(expectedLib, overwrite = true)
            }
        }

        // mecab_for_dart 2.0.3's dart_build hook resolves the Android NDK via
        // native_toolchain_c's clang resolver, which picks the FIRST clang it
        // finds (alphabetical glob order over installed NDKs). On machines
        // with NDK 25.x still installed, that clang's sysroot no longer ships
        // libc++_shared.so. Backfill the missing file in every installed
        // sysroot by copying from any sysroot that does have it, so the hook
        // succeeds regardless of which NDK the resolver picks.
        val requiredTriples = libcxxAbiToNdkTriple.values.toSet() + mecabHookLibcxxAliases.keys
        sysrootLibDirs.forEach { sysrootLibDir ->
            requiredTriples.forEach inner@{ triple ->
                val expectedLib = sysrootLibDir.resolve(triple).resolve("libc++_shared.so")
                if (expectedLib.exists()) return@inner

                val sourceLib = sysrootLibDirs
                    .asSequence()
                    .map { it.resolve(triple).resolve("libc++_shared.so") }
                    .firstOrNull(File::exists)
                    ?: return@inner

                expectedLib.parentFile.mkdirs()
                sourceLib.copyTo(expectedLib, overwrite = true)
            }
        }
    }
}

val ensureBundledLibCppShared by tasks.registering {
    inputs.property("androidNdkVersion", androidNdkVersion)
    inputs.property("libcxxAbiToNdkTriple", libcxxAbiToNdkTriple)
    outputs.dir(bundledLibCppSharedJniLibsDir)

    doLast {
        val sysrootLibDir = project.resolveAndroidNdkSysrootLibDir()

        val outputRoot = bundledLibCppSharedJniLibsDir.get().asFile.apply { mkdirs() }
        libcxxAbiToNdkTriple.forEach { (abi, ndkTriple) ->
            val sourceLib = sysrootLibDir.resolve(ndkTriple).resolve("libc++_shared.so")
            if (!sourceLib.exists()) {
                throw org.gradle.api.GradleException(
                    "Could not locate libc++_shared.so for $abi at $sourceLib",
                )
            }

            val destinationDir = outputRoot.resolve(abi).apply { mkdirs() }
            sourceLib.copyTo(destinationDir.resolve("libc++_shared.so"), overwrite = true)
        }
    }
}

val ensureBundledMecabNativeAssets by tasks.registering {
    inputs.property("mecabHookArchToAbi", mecabHookArchToAbi)
    inputs.property("requestedMecabAbis", requestedMecabAbis.sorted())
    inputs.dir(mecabHooksRunnerDir)
    outputs.files(
        requestedMecabAbis.map { abi ->
            flutterNativeAssetsJniLibsDir.resolve(abi).resolve("libmecab_dart.so")
        }
    )
    dependsOn(
        tasks.matching {
            it.name.startsWith("compileFlutterBuild") && it.name.endsWith("Release")
        }
    )

    doLast {
        if (!mecabHooksRunnerDir.exists()) {
            throw org.gradle.api.GradleException(
                "Could not find MeCab hook outputs under $mecabHooksRunnerDir",
            )
        }

        val jsonSlurper = JsonSlurper()
        val latestAssetByAbi = mutableMapOf<String, Pair<Long, File>>()

        mecabHooksRunnerDir.listFiles()
            ?.asSequence()
            ?.filter(File::isDirectory)
            ?.forEach { hookRunDir ->
                val inputFile = hookRunDir.resolve("input.json")
                val outputFile = hookRunDir.resolve("output.json")
                if (!inputFile.exists() || !outputFile.exists()) {
                    return@forEach
                }

                val input = jsonSlurper.parse(inputFile) as? Map<*, *> ?: return@forEach
                val config = input["config"] as? Map<*, *> ?: return@forEach
                val extensions = config["extensions"] as? Map<*, *> ?: return@forEach
                val codeAssets = extensions["code_assets"] as? Map<*, *> ?: return@forEach
                if (codeAssets["target_os"] != "android") {
                    return@forEach
                }

                val targetArch = codeAssets["target_architecture"]?.toString() ?: return@forEach
                val abi = mecabHookArchToAbi[targetArch] ?: return@forEach

                val output = jsonSlurper.parse(outputFile) as? Map<*, *> ?: return@forEach
                val assets = output["assets"] as? List<*> ?: return@forEach
                val mecabAssetFile = assets
                    .asSequence()
                    .mapNotNull { it as? Map<*, *> }
                    .mapNotNull { it["encoding"] as? Map<*, *> }
                    .firstOrNull { it["id"] == mecabNativeAssetId }
                    ?.get("file")
                    ?.toString()
                    ?.let(::File)
                    ?: return@forEach

                if (!mecabAssetFile.exists()) {
                    return@forEach
                }

                val candidateTimestamp = outputFile.lastModified()
                val existing = latestAssetByAbi[abi]
                if (existing == null || candidateTimestamp > existing.first) {
                    latestAssetByAbi[abi] = candidateTimestamp to mecabAssetFile
                }
            }

        val missingAbis = requestedMecabAbis.filterNot(latestAssetByAbi::containsKey)
        if (missingAbis.isNotEmpty()) {
            throw org.gradle.api.GradleException(
                "Could not locate MeCab native hook outputs for ${missingAbis.joinToString(", ")} under $mecabHooksRunnerDir",
            )
        }

        latestAssetByAbi.filterKeys(requestedMecabAbis::contains).forEach { (abi, asset) ->
            val destinationDir = flutterNativeAssetsJniLibsDir.resolve(abi).apply { mkdirs() }
            asset.second.copyTo(destinationDir.resolve("libmecab_dart.so"), overwrite = true)
        }
    }
}

tasks.matching { it.name.startsWith("compileFlutterBuild") }.configureEach {
    dependsOn(ensureMecabHookLibCppAliases)
}

tasks.matching { it.name.startsWith("packJniLibsflutterBuild") }.configureEach {
    finalizedBy(ensureBundledLibCppShared)
}

tasks.matching {
    it.name.startsWith("merge") &&
        (it.name.endsWith("JniLibFolders") || it.name.endsWith("NativeLibs"))
}.configureEach {
    dependsOn(ensureBundledLibCppShared)
    // A device-targeted build replaces Flutter's variant JNI directory with a
    // different ABI. AGP may otherwise reuse the previous ABI's merged output
    // even though the new native-assets manifest references new libraries.
    // Treat target-platform as a merge input so switching emulator/phone builds
    // forces the merge to rebuild instead of shipping SQLite/MeCab references
    // without the corresponding .so files.
    inputs.property("flutterNativeAssetAbis", requestedMecabAbis.sorted())
}

tasks.matching {
    it.name.startsWith("packJniLibsflutterBuild") && it.name.endsWith("Release")
}.configureEach {
    finalizedBy(ensureBundledMecabNativeAssets)
}

tasks.matching {
    it.name.startsWith("merge") &&
        it.name.contains("Release") &&
        (it.name.endsWith("JniLibFolders") || it.name.endsWith("NativeLibs"))
}.configureEach {
    dependsOn(ensureBundledMecabNativeAssets)
}

android {
    namespace = "moe.matthew.mekuru"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = androidNdkVersion

    androidResources {
        // The bundled Japanese fonts deflate by only ~12%. Stored, the engine
        // maps them instead of inflating both weights (4.3 MB) into memory.
        noCompress += "otf"
    }

    sourceSets {
        getByName("main") {
            // Make AGP merge libc++_shared.so from the dedicated dir populated
            // by ensureBundledLibCppShared. The upstream mecab_for_dart hook is
            // meant to register libc++_shared.so as a CodeAsset via the new
            // native_assets pipeline, but on recent GitHub-hosted runner images
            // its NDK resolver silently returns no tools and the workaround
            // ships nothing, so we bundle it ourselves through a regular AGP
            // jniLibs source set.
            jniLibs.srcDir(bundledLibCppSharedJniLibsDir.get().asFile)
        }
    }

    bundle {
        language {
            // Play adds a missing language split to a running app without
            // restarting it. On Android 10 the process keeps the removed APK
            // path, and libsqlite3.so / libmecab_dart.so (native-asset builds,
            // no DT_SONAME) can no longer be found: every query and lookup
            // fails until the app is killed (MEKURU-2E, MEKURU-2J). Keeping
            // all languages in the base APK means no split is ever added.
            enableSplit = false
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlin {
        compilerOptions {
            jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
        }
    }

    defaultConfig {
        applicationId = "moe.matthew.mekuru"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // Lets Play Console name functions in native crash reports. Only adds
        // metadata to the bundle, not to what users download.
        ndk { debugSymbolLevel = "SYMBOL_TABLE" }
    }

    // AGP 9 turns resValue() off by default; the flavors set app_name with it.
    buildFeatures { resValues = true }

    flavorDimensions += "variant"

    productFlavors {
        create("play") {
            dimension = "variant"
            resValue(type = "string", name = "app_name", value = "Mekuru")
        }
        create("parallel") {
            dimension = "variant"
            applicationIdSuffix = ".parallel"
            resValue(type = "string", name = "app_name", value = "Mekuru Parallel")
        }
    }

    signingConfigs {
        if (releaseSigningConfigured) {
            create("release") {
                storeFile = file(releaseKeystorePath!!)
                storePassword = releaseKeystorePassword!!
                keyAlias = releaseKeyAlias!!
                keyPassword = releaseKeyPassword!!
            }
        }
    }

    buildTypes {
        release {
            if (releaseSigningConfigured) {
                signingConfig = signingConfigs.getByName("release")
            } else if (isReleaseBuildRequested) {
                throw org.gradle.api.GradleException(
                    "Release signing is not configured. Set RELEASE_KEYSTORE_PATH, RELEASE_KEYSTORE_PASSWORD, RELEASE_KEY_ALIAS, and RELEASE_KEY_PASSWORD."
                )
            }
        }
    }
}

dependencies {
    // AGP 9 no longer lifts the compile classpath to the runtime versions.
    implementation("androidx.core:core-ktx:1.18.0")
    implementation("com.github.ankidroid:Anki-Android:v2.17.4")
    // High-quality sentence translation: Gemma 4 in Google's LiteRT-LM (GemmaBridge).
    implementation("com.google.ai.edge.litertlm:litertlm-android:0.17.1")
    testImplementation("junit:junit:4.13.2")
    // The real org.json for JVM unit tests; the android.jar stub throws.
    testImplementation("org.json:json:20250517")
}

flutter {
    source = "../.."
}
