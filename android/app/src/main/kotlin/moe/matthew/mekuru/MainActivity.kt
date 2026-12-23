package moe.matthew.mekuru

import android.app.Activity
import android.app.ActivityManager
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.DocumentsContract
import android.provider.DocumentsContract.Document
import android.provider.OpenableColumns
import android.provider.Settings
import android.view.View
import androidx.core.content.ContextCompat
import androidx.core.content.FileProvider
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.WindowInsetsControllerCompat
import com.ichi2.anki.FlashCardsContract
import com.ichi2.anki.api.AddContentApi
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import moe.matthew.mekuru.ocr.Avif
import java.io.File
import java.io.InputStream
import java.nio.ByteBuffer
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    companion object {
        private const val SAF_CHANNEL_NAME = "mekuru/android_saf"
        private const val ANKI_CHANNEL_NAME = "mekuru/ankidroid_native"
        private const val SYSTEM_UI_CHANNEL_NAME = "mekuru/android_system_ui"
        private const val TEXT_HANDOFF_CHANNEL_NAME = "mekuru/text_handoff"
        private const val TEST_LAB_CHANNEL_NAME = "mekuru/test_lab"
        private const val PROCESS_EXIT_CHANNEL_NAME = "mekuru/process_exit"
        private const val IMAGE_CONVERT_CHANNEL_NAME = "mekuru/image_convert"
        private const val REQUEST_OPEN_DOCUMENT_TREE = 7312
        private const val REQUEST_OPEN_DOCUMENT = 7313
        private const val REQUEST_CREATE_DOCUMENT = 7315

        /**
         * True between onResume and onPause. The full-backup service posts a
         * final notification only when nobody is looking at the app.
         */
        @Volatile var visible = false
            private set

        /**
         * Shared so a configuration change does not throw away everything
         * learned about the trees the reader is currently paging through.
         */
        private val resolutionCache = SafResolutionCache()

        /**
         * `decodeRgba` two at a time: each holds a full-size page several
         * times over, and a library grid of AVIF covers asks for all of them
         * at once.
         */
        private val avifDecoder = Executors.newFixedThreadPool(2)

        /**
         * The previous process's exit is told once per process: a new
         * activity (and engine) in the same process asks again.
         */
        private var processExitReported = false
    }

    private var pendingTreePickerResult: MethodChannel.Result? = null
    private var pendingDocumentPickerResult: MethodChannel.Result? = null
    private var pendingSave: Pair<File, MethodChannel.Result>? = null

    private val fullBackupBridge = FullBackupJobBridge(this)
    private var fullBackupRecovered = false
    private val gemmaBridge = GemmaBridge()
    private val openedFiles = OpenedFilesBridge(this)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        WindowCompat.enableEdgeToEdge(window)
        // A recreated activity gets its old intent again.
        if (savedInstanceState == null) openedFiles.receive(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        openedFiles.receive(intent)
    }

    override fun onResume() {
        super.onResume()
        visible = true
        // Once per activity instance: resume, cancel or wipe whatever job the
        // previous process left behind. The app is in the foreground here, so
        // starting the foreground service is always allowed.
        if (!fullBackupRecovered) {
            fullBackupRecovered = true
            FullBackupRecovery.run(this)
        }
    }

    override fun onPause() {
        visible = false
        super.onPause()
    }

    override fun onDestroy() {
        gemmaBridge.dispose()
        openedFiles.dispose()
        super.onDestroy()
    }

    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        // Used by touch alone, the app never gives the FlutterView input focus,
        // so hardware keys (the volume buttons and page turners the readers
        // listen for) went to the system until a text field had focused it.
        // hasFocus() also covers a focused child such as the EPUB WebView.
        val flutterView = findViewById<View>(FLUTTER_VIEW_ID) ?: return
        if (hasFocus && !flutterView.hasFocus()) flutterView.requestFocus()
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        if (fullBackupBridge.onRequestPermissionsResult(requestCode, grantResults)) return
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        fullBackupBridge.attach(flutterEngine.dartExecutor.binaryMessenger)
        gemmaBridge.attach(flutterEngine.dartExecutor.binaryMessenger)
        openedFiles.attach(flutterEngine.dartExecutor.binaryMessenger)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SAF_CHANNEL_NAME)
            .setMethodCallHandler { call, result ->
                try {
                    handleSafMethodCall(call, result)
                } catch (e: Exception) {
                    result.error("saf_error", e.message, null)
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ANKI_CHANNEL_NAME)
            .setMethodCallHandler { call, result ->
                try {
                    handleAnkiMethodCall(call, result)
                } catch (e: Exception) {
                    result.error("anki_error", e.message, null)
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SYSTEM_UI_CHANNEL_NAME)
            .setMethodCallHandler { call, result ->
                try {
                    handleSystemUiMethodCall(call, result)
                } catch (e: Exception) {
                    result.error("system_ui_error", e.message, null)
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, TEXT_HANDOFF_CHANNEL_NAME)
            .setMethodCallHandler { call, result ->
                try {
                    handleTextHandoffMethodCall(call, result)
                } catch (e: Exception) {
                    result.error("text_handoff_error", e.message, null)
                }
            }

        // `decodeRgba`: AVIF that Flutter cannot decode (Android 7-11 has no
        // platform AVIF decoder) as {width, height, rgba} through libavif, for
        // `decodeWithAvifFallback` in Dart. Null when it is not readable AVIF.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, IMAGE_CONVERT_CHANNEL_NAME)
            .setMethodCallHandler { call, result ->
                val bytes = call.arguments as? ByteArray
                if (call.method != "decodeRgba" || bytes == null) {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                avifDecoder.execute {
                    val reply = try {
                        Avif.decode(bytes)?.let { bitmap ->
                            val rgba = ByteBuffer.allocate(bitmap.byteCount)
                            bitmap.copyPixelsToBuffer(rgba)
                            val decoded = mapOf("width" to bitmap.width, "height" to bitmap.height, "rgba" to rgba.array())
                            bitmap.recycle()
                            decoded
                        }
                    } catch (e: Throwable) {
                        null
                    }
                    runOnUiThread {
                        try {
                            result.success(reply)
                        } catch (e: OutOfMemoryError) {
                            // Encoding the reply copies the page once more: a
                            // blank page, not a crash.
                            result.success(null)
                        }
                    }
                }
            }

        // Firebase Test Lab (which runs Play's pre-launch report) sets this on
        // every device, including the ones that pass as retail phones.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, TEST_LAB_CHANNEL_NAME)
            .setMethodCallHandler { _, result ->
                result.success(Settings.System.getString(contentResolver, "firebase.test.lab") == "true")
            }

        // Why the previous process ended (a low-memory kill in the
        // background, a crash, the user), as {reason, importance} from
        // ApplicationExitInfo. Null before Android 11 and after the first
        // answer.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, PROCESS_EXIT_CHANNEL_NAME)
            .setMethodCallHandler { _, result ->
                if (processExitReported || Build.VERSION.SDK_INT < Build.VERSION_CODES.R) {
                    result.success(null)
                    return@setMethodCallHandler
                }
                processExitReported = true
                val exit = try {
                    getSystemService(ActivityManager::class.java)
                        ?.getHistoricalProcessExitReasons(packageName, 0, 1)
                        ?.firstOrNull()
                } catch (e: Exception) {
                    null
                }
                result.success(exit?.let { mapOf("reason" to it.reason, "importance" to it.importance) })
            }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == REQUEST_OPEN_DOCUMENT) {
            handleDocumentPicked(resultCode, data)
            return
        }
        if (requestCode == REQUEST_CREATE_DOCUMENT) {
            handleDocumentCreated(resultCode, data)
            return
        }
        if (requestCode != REQUEST_OPEN_DOCUMENT_TREE) return

        val callback = pendingTreePickerResult
        pendingTreePickerResult = null

        if (callback == null) return

        if (resultCode != Activity.RESULT_OK) {
            callback.success(null)
            return
        }

        val treeUri = data?.data
        if (treeUri == null) {
            callback.success(null)
            return
        }

        try {
            val intentFlags = data.flags
            val takeFlags =
                (intentFlags and Intent.FLAG_GRANT_READ_URI_PERMISSION) or
                    (intentFlags and Intent.FLAG_GRANT_WRITE_URI_PERMISSION)
            contentResolver.takePersistableUriPermission(
                treeUri,
                takeFlags or Intent.FLAG_GRANT_READ_URI_PERMISSION,
            )

            callback.success(
                mapOf(
                    "treeUri" to treeUri.toString(),
                    "treeDocumentId" to safeGetTreeDocumentId(treeUri),
                ),
            )
        } catch (e: Exception) {
            callback.error("saf_tree_access_failed", e.message, null)
        }
    }

    private fun handleSafMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "pickDirectory" -> {
                requestDirectoryAccess(result)
            }
            "readBytesFromUri" -> {
                val uriString = call.argument<String>("uri")
                if (uriString.isNullOrBlank()) {
                    result.error("bad_args", "uri is required", null)
                    return
                }
                runIo(result) {
                    readBytesFromUri(Uri.parse(uriString))
                }
            }
            "readTextFromUri" -> {
                val uriString = call.argument<String>("uri")
                if (uriString.isNullOrBlank()) {
                    result.error("bad_args", "uri is required", null)
                    return
                }
                runIo(result) {
                    readTextFromUri(Uri.parse(uriString))
                }
            }
            "readBytesFromTreePath" -> {
                val treeUri = call.argument<String>("treeUri")
                val relativePath = call.argument<String>("relativePath")
                if (treeUri.isNullOrBlank() || relativePath == null) {
                    result.error("bad_args", "treeUri and relativePath are required", null)
                    return
                }
                runIo(result) {
                    readBytesFromTreePath(Uri.parse(treeUri), relativePath)
                }
            }
            "readTextFromTreePath" -> {
                val treeUri = call.argument<String>("treeUri")
                val relativePath = call.argument<String>("relativePath")
                if (treeUri.isNullOrBlank() || relativePath == null) {
                    result.error("bad_args", "treeUri and relativePath are required", null)
                    return
                }
                runIo(result) {
                    readTextFromTreePath(Uri.parse(treeUri), relativePath)
                }
            }
            "existsInTreePath" -> {
                val treeUri = call.argument<String>("treeUri")
                val relativePath = call.argument<String>("relativePath")
                if (treeUri.isNullOrBlank() || relativePath == null) {
                    result.error("bad_args", "treeUri and relativePath are required", null)
                    return
                }
                runIo(result) {
                    existsInTreePath(Uri.parse(treeUri), relativePath)
                }
            }
            "listNamesInTreeDir" -> {
                val treeUri = call.argument<String>("treeUri")
                val relativePath = call.argument<String>("relativePath") ?: ""
                if (treeUri.isNullOrBlank()) {
                    result.error("bad_args", "treeUri is required", null)
                    return
                }
                runIo(result) {
                    val (folders, files) = listChildrenInTreeDir(
                        Uri.parse(treeUri),
                        relativePath,
                        withDetails = true,
                    ).partition { it.isDirectory }
                    mapOf(
                        "files" to files.map { it.displayName },
                        "folders" to folders.map { it.displayName },
                    )
                }
            }
            "copyFromTreePath" -> {
                val treeUri = call.argument<String>("treeUri")
                val relativePath = call.argument<String>("relativePath")
                val destPath = call.argument<String>("destPath")
                if (treeUri.isNullOrBlank() || relativePath == null || destPath.isNullOrBlank()) {
                    result.error(
                        "bad_args",
                        "treeUri, relativePath and destPath are required",
                        null,
                    )
                    return
                }
                runIo(result) {
                    copyFromTreePath(Uri.parse(treeUri), relativePath, File(destPath))
                    null
                }
            }
            "listFilesInTreeDir" -> {
                val treeUri = call.argument<String>("treeUri")
                val relativePath = call.argument<String>("relativePath") ?: ""
                if (treeUri.isNullOrBlank()) {
                    result.error("bad_args", "treeUri is required", null)
                    return
                }
                runIo(result) {
                    val tree = Uri.parse(treeUri)
                    listChildrenInTreeDir(tree, relativePath, withDetails = true)
                        .filter { !it.isDirectory }
                        .map { child ->
                            mapOf(
                                "name" to child.displayName,
                                "size" to child.size,
                                "lastModified" to child.lastModified,
                                "uri" to buildTreeDocumentUri(tree, child.documentId)?.toString(),
                            )
                        }
                }
            }
            "getDocumentUriInTree" -> {
                val treeUri = call.argument<String>("treeUri")
                val relativePath = call.argument<String>("relativePath")
                if (treeUri.isNullOrBlank() || relativePath == null) {
                    result.error("bad_args", "treeUri and relativePath are required", null)
                    return
                }
                // Resolving a tree path queries the document provider, so it
                // must not run on the main thread.
                runIo(result) {
                    resolveTreeDocumentUri(Uri.parse(treeUri), relativePath)?.toString()
                }
            }
            "pickDocument" -> {
                val mimeTypes = call.argument<List<String>>("mimeTypes") ?: emptyList()
                requestDocument(mimeTypes, result)
            }
            "getFreeBytes" -> {
                val path = call.argument<String>("path")
                if (path.isNullOrBlank()) {
                    result.error("bad_args", "path is required", null)
                    return
                }
                runIo(result) { File(path).usableSpace }
            }
            "saveDocument" -> {
                val path = call.argument<String>("path")
                val name = call.argument<String>("name")
                val mimeType = call.argument<String>("mimeType")
                if (path.isNullOrBlank() || name.isNullOrBlank() || mimeType.isNullOrBlank()) {
                    result.error("bad_args", "path, name and mimeType are required", null)
                    return
                }
                saveDocument(File(path), name, mimeType, result)
            }
            else -> result.notImplemented()
        }
    }

    // ──────────────── Exports: save a finished file ────────────────

    /**
     * Lets the user choose where a copy of [source] goes, offering [name], and
     * streams it there. True when saved, false when cancelled. The file goes
     * by path so a book-sized export never crosses the method channel.
     */
    private fun saveDocument(source: File, name: String, mimeType: String, result: MethodChannel.Result) {
        if (pendingSave != null) {
            result.error("busy", "A save dialog is already open", null)
            return
        }
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = mimeType
            putExtra(Intent.EXTRA_TITLE, name)
        }
        try {
            startActivityForResult(intent, REQUEST_CREATE_DOCUMENT)
        } catch (e: ActivityNotFoundException) {
            // Same code as file_picker's saveFile on a device without one.
            result.error("explorer_not_found", e.message, null)
            return
        }
        pendingSave = source to result
    }

    private fun handleDocumentCreated(resultCode: Int, data: Intent?) {
        val (source, callback) = pendingSave ?: return
        pendingSave = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            callback.success(false)
            return
        }
        runIo(callback) {
            source.inputStream().use { input ->
                // "wt": "w" does not truncate on Android 10+, which left an older,
                // longer file's tail after the new bytes. Opened after the source
                // so a failure before writing leaves an existing file as it was.
                val output = contentResolver.openOutputStream(uri, "wt") ?: throw IllegalStateException("open_failed")
                try {
                    output.use { input.copyTo(it) }
                } catch (e: Exception) {
                    // Its old content is gone: no half-written book left where the user asked for one.
                    try {
                        DocumentsContract.deleteDocument(contentResolver, uri)
                    } catch (_: Exception) {
                    }
                    throw e
                }
            }
            true
        }
    }

    // ──────────────── Full backup: document picker ────────────────

    private fun requestDocument(mimeTypes: List<String>, result: MethodChannel.Result) {
        if (pendingDocumentPickerResult != null) {
            result.error("busy", "A document picker request is already in progress", null)
            return
        }
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "*/*"
            if (mimeTypes.isNotEmpty()) {
                putExtra(Intent.EXTRA_MIME_TYPES, mimeTypes.toTypedArray())
            }
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            addFlags(Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION)
        }
        try {
            startActivityForResult(intent, REQUEST_OPEN_DOCUMENT)
        } catch (e: ActivityNotFoundException) {
            // No picker app; pending stays clear so the next try is not busy.
            result.error("explorer_not_found", e.message, null)
            return
        }
        pendingDocumentPickerResult = result
    }

    private fun handleDocumentPicked(resultCode: Int, data: Intent?) {
        val callback = pendingDocumentPickerResult ?: return
        pendingDocumentPickerResult = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            callback.success(null)
            return
        }
        // Querying the provider for the size can block on a cold provider.
        runIo(callback) {
            try {
                contentResolver.takePersistableUriPermission(uri, Intent.FLAG_GRANT_READ_URI_PERMISSION)
            } catch (_: SecurityException) {
                // Not persistable; the grant still lasts for this process.
            }
            mapOf("uri" to uri.toString(), "sizeBytes" to documentSize(uri))
        }
    }

    /** Size of a document, or 0 when the provider does not report one. */
    private fun documentSize(uri: Uri): Long {
        try {
            contentResolver.query(uri, arrayOf(OpenableColumns.SIZE), null, null, null)?.use { cursor ->
                val sizeIdx = cursor.getColumnIndex(OpenableColumns.SIZE)
                if (cursor.moveToFirst() && sizeIdx >= 0 && !cursor.isNull(sizeIdx)) {
                    return cursor.getLong(sizeIdx)
                }
            }
        } catch (_: Exception) {
            // Fall through to the descriptor length.
        }
        return try {
            contentResolver.openAssetFileDescriptor(uri, "r")?.use { it.length } ?: 0L
        } catch (_: Exception) {
            0L
        }
    }

    // AnkiDroid's content provider can block for seconds while its process
    // cold-starts, so every AddContentApi call must run via runIo — querying
    // the provider on the main thread ANRs the app.
    private fun handleAnkiMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "isApiAvailable" -> {
                runIo(result) {
                    AddContentApi.getAnkiDroidPackageName(applicationContext) != null
                }
            }
            "getModelList" -> {
                runIo(result) {
                    AddContentApi(applicationContext).modelList
                }
            }
            "getFieldList" -> {
                val modelId = call.longArgument("modelId")
                if (modelId == null) {
                    result.error("bad_args", "modelId is required", null)
                    return
                }
                runIo(result) {
                    AddContentApi(applicationContext).getFieldList(modelId)?.toList()
                }
            }
            "getDeckList" -> {
                runIo(result) {
                    AddContentApi(applicationContext).deckList
                }
            }
            "addNote" -> {
                val modelId = call.longArgument("modelId")
                val deckId = call.longArgument("deckId")
                val fields = call.argument<List<String>>("fields")
                val tags = call.argument<List<String>>("tags") ?: emptyList()
                if (modelId == null || deckId == null || fields == null) {
                    result.error("bad_args", "modelId, deckId and fields are required", null)
                    return
                }
                runIo(result) {
                    AddContentApi(applicationContext).addNote(
                        modelId,
                        deckId,
                        fields.toTypedArray(),
                        tags.toSet(),
                    )
                }
            }
            "addMedia" -> {
                val path = call.argument<String>("path")
                val name = call.argument<String>("name")
                if (path == null || name == null) {
                    result.error("bad_args", "path and name are required", null)
                    return
                }
                runIo(result) { addAnkiMedia(File(path), name) }
            }
            "hasDuplicateInDeck" -> {
                val modelId = call.longArgument("modelId")
                val deckId = call.longArgument("deckId")
                val firstFieldValue = call.argument<String>("firstFieldValue")

                if (modelId == null || deckId == null || firstFieldValue.isNullOrBlank()) {
                    result.success(false)
                    return
                }

                runIo(result) {
                    hasDuplicateInDeck(
                        modelId = modelId,
                        deckId = deckId,
                        firstFieldValue = firstFieldValue,
                    )
                }
            }
            else -> result.notImplemented()
        }
    }

    /**
     * `translateElsewhere`: hands {text} to the apps that process text, as
     * the text-selection menu's Translate does, so Google Translate answers
     * with its popup over Mekuru. Several such apps get a chooser titled
     * {chooserTitle}. Replies false when no app processes text.
     */
    private fun handleTextHandoffMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "translateElsewhere" -> {
                val text = call.argument<String>("text")
                val chooserTitle = call.argument<String>("chooserTitle")
                if (text == null || chooserTitle == null) {
                    result.error("bad_args", "text and chooserTitle are required", null)
                    return
                }

                val intent = Intent(Intent.ACTION_PROCESS_TEXT)
                    .setType("text/plain")
                    .putExtra(Intent.EXTRA_PROCESS_TEXT, text)
                    .putExtra(Intent.EXTRA_PROCESS_TEXT_READONLY, true)
                val handlers = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    packageManager.queryIntentActivities(
                        intent,
                        PackageManager.ResolveInfoFlags.of(0),
                    )
                } else {
                    @Suppress("DEPRECATION")
                    packageManager.queryIntentActivities(intent, 0)
                }
                if (handlers.isEmpty()) {
                    result.success(false)
                    return
                }

                startActivity(
                    if (handlers.size == 1) intent else Intent.createChooser(intent, chooserTitle),
                )
                result.success(true)
            }
            else -> result.notImplemented()
        }
    }

    private fun handleSystemUiMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "setSystemBarsVisible" -> {
                val visible = call.argument<Boolean>("visible")
                if (visible == null) {
                    result.error("bad_args", "visible is required", null)
                    return
                }

                setSystemBarsVisible(visible)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun setSystemBarsVisible(visible: Boolean) {
        val controller = WindowCompat.getInsetsController(window, window.decorView)
        controller.systemBarsBehavior =
            WindowInsetsControllerCompat.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
        controller.isAppearanceLightStatusBars = false
        controller.isAppearanceLightNavigationBars = false

        if (visible) {
            controller.show(WindowInsetsCompat.Type.systemBars())
        } else {
            controller.hide(WindowInsetsCompat.Type.systemBars())
        }
    }

    private fun runIo(
        result: MethodChannel.Result,
        task: () -> Any?,
    ) {
        Thread {
            try {
                val value = task()
                runOnUiThread { result.success(value) }
            } catch (e: SafFailure) {
                runOnUiThread { result.error(e.code, e.reason, e.details()) }
            } catch (e: Exception) {
                runOnUiThread {
                    result.error("saf_io_error", describeThrowable(e), null)
                }
            }
        }.start()
    }

    /** Hands AnkiDroid a word audio clip; returns the `[sound:…]` text for a field. */
    private fun addAnkiMedia(file: File, name: String): String? {
        val anki = AddContentApi.getAnkiDroidPackageName(applicationContext) ?: return null
        val uri = FileProvider.getUriForFile(this, "$packageName.wordaudio", file)
        grantUriPermission(anki, uri, Intent.FLAG_GRANT_READ_URI_PERMISSION)
        try {
            return AddContentApi(applicationContext).addMediaFromUri(uri, name, "audio")
        } finally {
            revokeUriPermission(uri, Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }
    }

    private fun hasDuplicateInDeck(
        modelId: Long,
        deckId: Long,
        firstFieldValue: String,
    ): Boolean {
        if (!canQueryAnkiDuplicates()) return false

        val api = AddContentApi(applicationContext)
        val duplicates = api.findDuplicateNotes(modelId, firstFieldValue)
        if (duplicates.isEmpty()) return false

        return duplicates.any { noteInfo ->
            noteInfo != null && noteHasCardInDeck(noteInfo.getId(), deckId)
        }
    }

    private fun canQueryAnkiDuplicates(): Boolean {
        val provider = packageManager.resolveContentProvider(
            FlashCardsContract.AUTHORITY,
            PackageManager.GET_META_DATA,
        )
        if (provider == null) return false

        return ContextCompat.checkSelfPermission(
            applicationContext,
            AddContentApi.READ_WRITE_PERMISSION,
        ) == PackageManager.PERMISSION_GRANTED
    }

    private fun noteHasCardInDeck(noteId: Long, deckId: Long): Boolean {
        val noteUri = Uri.withAppendedPath(
            FlashCardsContract.Note.CONTENT_URI,
            noteId.toString(),
        )
        val cardsUri = Uri.withAppendedPath(noteUri, "cards")
        val projection = arrayOf(FlashCardsContract.Card.DECK_ID)

        contentResolver.query(cardsUri, projection, null, null, null)?.use { cursor ->
            val deckIdIndex = cursor.getColumnIndex(FlashCardsContract.Card.DECK_ID)
            while (cursor.moveToNext()) {
                if (deckIdIndex >= 0 && cursor.getLong(deckIdIndex) == deckId) {
                    return true
                }
            }
        }

        return false
    }

    private fun requestDirectoryAccess(result: MethodChannel.Result) {
        if (pendingTreePickerResult != null) {
            result.error("busy", "A directory picker request is already in progress", null)
            return
        }

        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).apply {
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            addFlags(Intent.FLAG_GRANT_WRITE_URI_PERMISSION)
            addFlags(Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION)
            addFlags(Intent.FLAG_GRANT_PREFIX_URI_PERMISSION)
        }

        try {
            startActivityForResult(intent, REQUEST_OPEN_DOCUMENT_TREE)
        } catch (e: ActivityNotFoundException) {
            // No picker app; pending stays clear so the next try is not busy.
            result.error("explorer_not_found", e.message, null)
            return
        }
        pendingTreePickerResult = result
    }

    /**
     * A SAF operation that failed for a reason worth reporting.
     *
     * Reads used to collapse every failure into a bare `null`, so a crash
     * report could say a file could not be read but never why. [code] and
     * [reason] travel to Dart as the method channel error, and [details] adds
     * the provider authority and the stage that failed. Nothing here carries a
     * file path or user content.
     */
    private class SafFailure(
        val code: String,
        val reason: String,
        val authority: String?,
        val stage: String,
    ) : Exception(reason) {
        fun details(): Map<String, String?> =
            mapOf("authority" to authority, "stage" to stage)
    }

    private fun describeThrowable(e: Throwable): String {
        val message = e.message
        return if (message.isNullOrBlank()) {
            e.javaClass.simpleName
        } else {
            "${e.javaClass.simpleName}: $message"
        }
    }

    /** Opens [uri] and runs [block] on it, reporting any failure as a [SafFailure]. */
    private fun <T> withInputStream(uri: Uri, block: (InputStream) -> T): T {
        try {
            val input = contentResolver.openInputStream(uri)
                ?: throw SafFailure(
                    "saf_open_failed",
                    "The document provider returned no stream for the document",
                    uri.authority,
                    "open",
                )
            return input.use(block)
        } catch (e: SafFailure) {
            throw e
        } catch (e: Exception) {
            throw SafFailure("saf_read_failed", describeThrowable(e), uri.authority, "read")
        }
    }

    private fun readBytesFromUri(uri: Uri): ByteArray =
        withInputStream(uri) { it.readBytes() }

    /**
     * Streams a document to [dest] without holding it in memory: an archive is
     * book-sized, and a byte array that size through the method channel crashed
     * the app.
     */
    private fun copyFromTreePath(treeUri: Uri, relativePath: String, dest: File) {
        readTreePath(treeUri, relativePath) { documentUri ->
            withInputStream(documentUri) { source ->
                dest.outputStream().use { source.copyTo(it) }
            }
        }
    }

    private fun readTextFromUri(uri: Uri): String =
        readBytesFromUri(uri).toString(Charsets.UTF_8)

    private fun readBytesFromTreePath(treeUri: Uri, relativePath: String): ByteArray =
        readTreePath(treeUri, relativePath, ::readBytesFromUri)

    private fun readTextFromTreePath(treeUri: Uri, relativePath: String): String =
        readTreePath(treeUri, relativePath, ::readTextFromUri)

    /**
     * Resolves [relativePath] and reads it with [read].
     *
     * A failed read drops everything cached for the tree, so a document that
     * has since been moved, deleted or had its grant revoked cannot keep being
     * served from stale state — the next attempt resolves from scratch.
     */
    private fun <T> readTreePath(
        treeUri: Uri,
        relativePath: String,
        read: (Uri) -> T,
    ): T {
        val documentUri = requireTreeDocumentUri(treeUri, relativePath)
        return try {
            read(documentUri)
        } catch (e: Exception) {
            resolutionCache.invalidateTree(treeUri.toString())
            throw e
        }
    }

    private fun requireTreeDocumentUri(treeUri: Uri, relativePath: String): Uri =
        resolveTreeDocumentUri(treeUri, relativePath)
            ?: throw SafFailure(
                "saf_document_not_found",
                "No document matching the requested path exists under the granted tree",
                treeUri.authority,
                "resolve",
            )

    private fun existsInTreePath(treeUri: Uri, relativePath: String): Boolean {
        val docUri = resolveTreeDocumentUri(treeUri, relativePath) ?: return false
        return try {
            contentResolver.openFileDescriptor(docUri, "r")?.use { true } ?: false
        } catch (_: Exception) {
            false
        }
    }

    /**
     * Lists a directory, always reading it fresh.
     *
     * This backs the folder picker, where showing a file the user just added
     * matters more than saving a query, so it never serves the cached index —
     * it refreshes it instead, which later resolutions then reuse.
     *
     * [withDetails] adds size, time and type to each child; the resolver walk does not need them.
     */
    private fun listChildrenInTreeDir(
        treeUri: Uri,
        relativePath: String,
        withDetails: Boolean = false,
    ): List<SafChildDocument> {
        val parentDocId = resolveTreeDocumentId(treeUri, relativePath) ?: return emptyList()
        val children = listChildDocuments(treeUri, parentDocId, withDetails)
        resolutionCache.putChildIndex(
            treeUri.toString(),
            parentDocId,
            SafTreePathResolver.indexChildren(children),
        )
        return children
    }

    private fun listChildDocuments(
        treeUri: Uri,
        parentDocumentId: String,
        withDetails: Boolean = false,
    ): List<SafChildDocument> {
        val childrenUri = try {
            DocumentsContract.buildChildDocumentsUriUsingTree(treeUri, parentDocumentId)
        } catch (_: Exception) {
            return emptyList()
        }
        val children = mutableListOf<SafChildDocument>()
        val projection = if (withDetails) {
            arrayOf(
                Document.COLUMN_DOCUMENT_ID,
                Document.COLUMN_DISPLAY_NAME,
                Document.COLUMN_MIME_TYPE,
                Document.COLUMN_SIZE,
                Document.COLUMN_LAST_MODIFIED,
            )
        } else {
            arrayOf(Document.COLUMN_DOCUMENT_ID, Document.COLUMN_DISPLAY_NAME)
        }
        try {
            contentResolver.query(childrenUri, projection, null, null, null)?.use { cursor ->
                val idIdx = cursor.getColumnIndex(Document.COLUMN_DOCUMENT_ID)
                val nameIdx = cursor.getColumnIndex(Document.COLUMN_DISPLAY_NAME)
                val mimeIdx = cursor.getColumnIndex(Document.COLUMN_MIME_TYPE)
                val sizeIdx = cursor.getColumnIndex(Document.COLUMN_SIZE)
                val modifiedIdx = cursor.getColumnIndex(Document.COLUMN_LAST_MODIFIED)
                if (idIdx < 0 || nameIdx < 0) return@use
                while (cursor.moveToNext()) {
                    val documentId = cursor.getString(idIdx) ?: continue
                    val displayName = cursor.getString(nameIdx) ?: continue
                    children.add(
                        SafChildDocument(
                            documentId,
                            displayName,
                            size = if (sizeIdx >= 0 && !cursor.isNull(sizeIdx)) cursor.getLong(sizeIdx) else -1L,
                            lastModified = if (modifiedIdx >= 0 && !cursor.isNull(modifiedIdx)) cursor.getLong(modifiedIdx) else 0L,
                            isDirectory = mimeIdx >= 0 && cursor.getString(mimeIdx) == Document.MIME_TYPE_DIR,
                        ),
                    )
                }
            }
        } catch (_: Exception) {
            return emptyList()
        }
        return children
    }

    /**
     * Resolves [relativePath] inside [treeUri] to the provider's document ID.
     *
     * Appending the path to the tree document ID is correct and cheap for
     * path-shaped providers, so it is tried first and verified against the
     * provider. Everything else has opaque document IDs and has to be resolved
     * by walking the children cursors; see [SafTreePathResolver].
     */
    private fun resolveTreeDocumentId(treeUri: Uri, relativePath: String): String? {
        val treeDocId = safeGetTreeDocumentId(treeUri) ?: return null
        val segments = SafTreePathResolver.splitSegments(relativePath) ?: return null
        if (segments.isEmpty()) return treeDocId

        val treeKey = treeUri.toString()
        val fullPath = segments.joinToString("/")
        resolutionCache.documentId(treeKey, fullPath)?.let { return it }

        // Skip the append attempt once this tree has proved it does not accept
        // derived IDs; on a network provider that failed query is a wasted
        // round trip on every single lookup.
        val triedFastPath = !resolutionCache.isKnownOpaque(treeKey)
        if (triedFastPath) {
            val joined = SafTreePathResolver.joinDocumentId(treeDocId, segments)
            if (documentIdResolves(treeUri, joined)) {
                resolutionCache.putDocumentId(treeKey, fullPath, joined)
                return joined
            }
        }

        val walked = SafTreePathResolver.resolveCached(
            treeKey,
            treeDocId,
            segments,
            resolutionCache,
        ) { parentDocumentId ->
            listChildDocuments(treeUri, parentDocumentId)
        }

        // Only conclude the tree is opaque when the walk found a document the
        // append could not name. A plain missing file says nothing about the
        // provider's ID shape, and marking a path-shaped tree opaque would cost
        // it the fast path forever.
        if (triedFastPath && walked != null) {
            resolutionCache.markOpaque(treeKey)
        }
        return walked
    }

    private fun resolveTreeDocumentUri(treeUri: Uri, relativePath: String): Uri? {
        val documentId = resolveTreeDocumentId(treeUri, relativePath) ?: return null
        return buildTreeDocumentUri(treeUri, documentId)
    }

    private fun buildTreeDocumentUri(treeUri: Uri, documentId: String): Uri? {
        return try {
            DocumentsContract.buildDocumentUriUsingTree(treeUri, documentId)
        } catch (_: Exception) {
            null
        }
    }

    /**
     * True when [documentId] names a real document in [treeUri].
     *
     * The provider must both return a row and echo back the same document ID.
     * A well-behaved provider throws for an unknown ID, but a lenient one can
     * hand back a fabricated row for a concatenated ID it never issued, which
     * would send the caller off to read a document that does not exist. A
     * provider that canonicalises IDs instead falls through to the slower walk,
     * which still resolves correctly.
     */
    private fun documentIdResolves(treeUri: Uri, documentId: String): Boolean {
        val documentUri = buildTreeDocumentUri(treeUri, documentId) ?: return false
        return try {
            contentResolver.query(
                documentUri,
                arrayOf(Document.COLUMN_DOCUMENT_ID),
                null,
                null,
                null,
            )?.use { cursor ->
                if (!cursor.moveToFirst()) return@use false
                val idIdx = cursor.getColumnIndex(Document.COLUMN_DOCUMENT_ID)
                idIdx >= 0 && cursor.getString(idIdx) == documentId
            } ?: false
        } catch (_: Exception) {
            false
        }
    }

    private fun safeGetTreeDocumentId(treeUri: Uri): String? {
        return try {
            DocumentsContract.getTreeDocumentId(treeUri)
        } catch (_: Exception) {
            null
        }
    }

    private fun MethodCall.longArgument(name: String): Long? {
        val value = (arguments as? Map<*, *>)?.get(name)
        return when (value) {
            is Int -> value.toLong()
            is Long -> value
            is Number -> value.toLong()
            else -> null
        }
    }
}
