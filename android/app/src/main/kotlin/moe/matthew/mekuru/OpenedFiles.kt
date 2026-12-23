package moe.matthew.mekuru

import android.app.Activity
import android.content.ClipData
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.provider.OpenableColumns
import android.system.ErrnoException
import android.system.OsConstants
import android.util.Log
import androidx.core.content.IntentCompat
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

/** Marks the launch of [MainActivity] that carries opened files in its clip data. */
private const val EXTRA_OPENED_FILES = "moe.matthew.mekuru.OPENED_FILES"

/**
 * Where "Open with" and Share in another app arrive. It shows nothing: it
 * hands the files to [MainActivity] and is gone.
 *
 * Android starts it inside the other app's task. [MainActivity] must not start
 * there: beside a Mekuru that is already open it would be a second engine on
 * the same database. So this starts it as the launcher icon does, which
 * brings the one Mekuru there is to the front, or starts it in its own task.
 */
class OpenFileActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val uris = openedUris(intent)
        if (uris.isNotEmpty()) openMekuru(uris)
        finish()
    }

    private fun openedUris(intent: Intent): List<Uri> {
        val uris = when (intent.action) {
            Intent.ACTION_VIEW -> listOf(intent.data)
            Intent.ACTION_SEND -> listOf(
                IntentCompat.getParcelableExtra(intent, Intent.EXTRA_STREAM, Uri::class.java),
            )
            Intent.ACTION_SEND_MULTIPLE ->
                IntentCompat.getParcelableArrayListExtra(intent, Intent.EXTRA_STREAM, Uri::class.java).orEmpty()
            else -> emptyList()
        }
        // file: paths are not Mekuru's to read, and may point into its own storage.
        return uris.filterNotNull().filter { it.scheme == "content" }
    }

    private fun openMekuru(uris: List<Uri>) {
        // The launcher's own intent, so a later tap on the icon finds this task.
        val launch = Intent(Intent.ACTION_MAIN)
            .addCategory(Intent.CATEGORY_LAUNCHER)
            .setClass(this, MainActivity::class.java)
            .addFlags(
                Intent.FLAG_ACTIVITY_NEW_TASK or
                    // Closes a system picker or browser tab left on top of Mekuru.
                    Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP,
            )
            .putExtra(EXTRA_OPENED_FILES, true)
        launch.clipData = ClipData.newRawUri("", uris.first()).apply {
            uris.drop(1).forEach { addItem(ClipData.Item(it)) }
        }
        try {
            // This activity's right to read the files ends with it; the flag
            // gives them to MainActivity.
            startActivity(Intent(launch).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION))
        } catch (e: SecurityException) {
            // The other app gave no right to read them. Mekuru opens anyway,
            // to say that the file couldn't be read.
            Log.w("OpenFileActivity", "The files came without a read grant", e)
            startActivity(launch)
        }
    }
}

/**
 * Method channel `mekuru/opened_files`: the files other apps opened in Mekuru.
 *  - `take()`: those that arrived since the last call, as `{uri, name}`.
 *  - `copy({uri, path})`: streams one to `path`. Fails with `storage_full`, or
 *    with `unreadable`.
 * Calls Dart's `opened` when files arrive.
 */
class OpenedFilesBridge(private val activity: Activity) {
    /** Not one thread: files opened during a long copy must not wait for it to be told. */
    private val worker = Executors.newCachedThreadPool()
    private var channel: MethodChannel? = null

    /** Main thread only. */
    private var pending = listOf<Uri>()

    fun attach(messenger: BinaryMessenger) {
        channel = MethodChannel(messenger, "mekuru/opened_files").apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "take" -> {
                        val uris = pending
                        pending = emptyList()
                        reply(result) { uris.map { mapOf("uri" to it.toString(), "name" to nameOf(it)) } }
                    }
                    "copy" -> {
                        val uri = Uri.parse(call.argument<String>("uri")!!)
                        val path = call.argument<String>("path")!!
                        reply(result) {
                            copy(uri, File(path))
                            null
                        }
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    /** Takes the files [intent] brings, when it is [OpenFileActivity]'s. */
    fun receive(intent: Intent) {
        if (!intent.getBooleanExtra(EXTRA_OPENED_FILES, false)) return
        // Reopened from Recents after its process died: opened back then.
        if (intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return
        val clip = intent.clipData ?: return
        pending = pending + (0 until clip.itemCount).mapNotNull { clip.getItemAt(it).uri }
        channel?.invokeMethod("opened", null)
    }

    fun dispose() {
        worker.shutdown()
    }

    /** Runs [task] on [worker]: another app's provider can take seconds to answer. */
    private fun reply(result: MethodChannel.Result, task: () -> Any?) {
        worker.execute {
            try {
                val value = task()
                activity.runOnUiThread { result.success(value) }
            } catch (e: Exception) {
                val full = generateSequence<Throwable>(e) { it.cause }
                    .any { it is ErrnoException && it.errno == OsConstants.ENOSPC }
                activity.runOnUiThread {
                    // Its type, not its message: a provider's can hold a path.
                    result.error(if (full) "storage_full" else "unreadable", e.javaClass.simpleName, null)
                }
            }
        }
    }

    private fun nameOf(uri: Uri): String {
        val name = try {
            activity.contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
                ?.use { if (it.moveToFirst()) it.getString(0) else null }
        } catch (_: Exception) {
            null
        }
        return name ?: uri.lastPathSegment?.substringAfterLast('/') ?: ""
    }

    private fun copy(uri: Uri, target: File) {
        val source = activity.contentResolver.openInputStream(uri) ?: throw IllegalStateException("no stream")
        source.use { input -> target.outputStream().use { input.copyTo(it) } }
    }
}