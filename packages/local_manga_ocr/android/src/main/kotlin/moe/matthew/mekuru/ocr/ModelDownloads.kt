package moe.matthew.mekuru.ocr

import android.content.Context
import android.os.Build
import androidx.work.WorkerParameters
import org.json.JSONObject
import java.io.File
import java.io.FileOutputStream
import java.io.IOException
import java.net.HttpURLConnection
import java.net.URL
import java.security.MessageDigest
import java.util.concurrent.CancellationException
import kotlin.concurrent.withLock

data class ModelFile(val name: String, val bytes: Long, val sha256: String, val url: String) {
    init {
        require(name.matches(Regex("[a-zA-Z0-9_.-]+")) && !name.startsWith(".")) { "invalid_model_name" }
        require(bytes > 0 && sha256.matches(Regex("[a-f0-9]{64}"))) { "invalid_manifest" }
        require(url.startsWith("https://")) { "model_requires_https" }
    }
}
fun sha256(file: File): String {
    val digest = MessageDigest.getInstance("SHA-256")
    file.inputStream().buffered().use { stream ->
        val bytes = ByteArray(64*1024)
        while (true) {
            val count = stream.read(bytes)
            if (count < 0) break
            digest.update(bytes, 0, count)
        }
    }
    return digest.digest().joinToString("") { "%02x".format(it) }
}

/** Streaming, resumable transfer. Final hashes, rather than ETags, establish
 * model identity. ETags only prevent appending bytes from different responses. */
class ModelTransfer(
    private val open: (String) -> HttpURLConnection = { URL(it).openConnection() as HttpURLConnection }
) {
    @Volatile private var connection: HttpURLConnection? = null
    fun interrupt() { connection?.disconnect() }
    fun download(spec: ModelFile, file: File, stopped: () -> Boolean = { false },
                 progress: (Long) -> Unit = {}) {
        fun checkpoint() { if (stopped()) throw CancellationException("download_cancelled") }
        checkpoint()
        if (file.isFile && file.length() == spec.bytes && sha256(file) == spec.sha256) return
        requireNotNull(file.parentFile).mkdirs()
        if (file.length() >= spec.bytes) file.delete()
        val etagFile = File(file.path + ".etag")
        val offset = file.length()
        val request = open(spec.url)
        connection = request
        request.connectTimeout = 15000
        request.readTimeout = 15000
        request.setRequestProperty("Accept-Encoding", "identity")
        if (offset > 0) {
            request.setRequestProperty("Range", "bytes=" + offset + "-")
            if (etagFile.isFile) request.setRequestProperty("If-Range", etagFile.readText())
        }
        try {
            val code = request.responseCode
            val append = code == 206 && offset > 0
            if (code != 200 && code != 206) throw IOException("download_http_" + code)
            if (append) {
                val range = request.getHeaderField("Content-Range") ?: ""
                val match = Regex("bytes (\\d+)-(\\d+)/(\\d+)").matchEntire(range)
                if (match == null || match.groupValues[1].toLong() != offset ||
                    match.groupValues[2].toLong() != spec.bytes-1 ||
                    match.groupValues[3].toLong() != spec.bytes) {
                    throw IOException("invalid_content_range")
                }
                val previous = if (etagFile.isFile) etagFile.readText() else null
                val returned = request.getHeaderField("ETag")
                if (previous != null && returned != null && previous != returned) {
                    file.delete(); etagFile.delete()
                    throw IOException("download_changed")
                }
            }
            val length = request.contentLengthLong
            val expected = spec.bytes - if (append) offset else 0
            if (length >= 0 && length != expected) throw IOException("download_size_mismatch")
            val free = requireNotNull(file.parentFile).usableSpace
            if (free > 0 && free < expected + 8*1024*1024) throw IOException("insufficient_storage")
            request.getHeaderField("ETag")?.let { etagFile.writeText(it) }
            var received = if (append) offset else 0L
            request.inputStream.use { input ->
                FileOutputStream(file, append).use { output ->
                    val buffer = ByteArray(64*1024)
                    while (true) {
                        checkpoint()
                        val count = input.read(buffer)
                        if (count < 0) break
                        received += count
                        if (received > spec.bytes) throw IOException("download_size_mismatch")
                        output.write(buffer, 0, count)
                        progress(received)
                    }
                    output.fd.sync()
                }
            }
            checkpoint()
            if (file.length() != spec.bytes) throw IOException("download_incomplete")
            if (sha256(file) != spec.sha256) {
                file.delete(); etagFile.delete()
                throw IOException("download_hash_mismatch")
            }
            etagFile.delete()
        } finally {
            request.disconnect()
            connection = null
        }
    }
}

class ModelPack(private val context: Context) {
    val manifest: JSONObject = JSONObject(context.assets.open("local_manga_ocr/manifest.json")
        .bufferedReader().use { it.readText() })
    val version = manifest.getString("version")
    val files = manifest.getJSONArray("files").objects().map {
        ModelFile(it.getString("name"), it.getLong("bytes"), it.getString("sha256"), it.getString("url"))
    }
    private val root = File(context.noBackupFilesDir, "local_manga_ocr")
    val staging = File(root, version + ".partial")
    val installedDirectory = File(root, version)
    val download = DownloadRecord(File(root, "download.json"))
    init {
        val previous=File(root,version+".previous")
        if(!installedDirectory.exists() && previous.exists()) previous.renameTo(installedDirectory)
    }
    // Any 64-bit ABI: phones are arm64; x86_64 covers the emulator used for verification.
    val supported get() = Build.SUPPORTED_64_BIT_ABIS.isNotEmpty()
    fun installed(): Boolean = File(installedDirectory, "INSTALLED").isFile &&
        files.all { File(installedDirectory, it.name).length() == it.bytes }
    fun verify() {
        check(installed()) { "model_missing" }
        for (spec in files) check(sha256(File(installedDirectory, spec.name)) == spec.sha256) {
            "model_corrupt"
        }
    }
    fun state(): JSONObject = OcrWrites.lock.withLock {
        val state = download.read()
        val ready = installed()
        if (ready) state.put("status", "installed")
        state.put("installed", ready).put("supported", supported)
            .put("version", version).put("totalBytes", files.sumOf { it.bytes })
            .put("downloadedBytes", if (ready) files.sumOf { it.bytes }
                else files.sumOf { File(staging, it.name).length().coerceAtMost(it.bytes) })
    }
    fun install(downloadId: String?) = OcrWrites.lock.withLock {
        check(download.isWanted(downloadId)) { "download_cancelled" }
        for (spec in files) {
            val file = File(staging, spec.name)
            check(file.length() == spec.bytes && sha256(file) == spec.sha256) { "model_corrupt" }
        }
        check(!OcrRuntime.hasModelLease()) { "model_busy" }
        OcrWrites.atomic(File(staging, "INSTALLED"), version)
        val previous=File(root,version+".previous")
        if (previous.exists()) previous.deleteRecursively()
        if (installedDirectory.exists()) check(installedDirectory.renameTo(previous)) { "model_install_failed" }
        if (!staging.renameTo(installedDirectory)) {
            previous.renameTo(installedDirectory)
            error("model_install_failed")
        }
        previous.deleteRecursively()
        download.report(downloadId, "installed")
    }
    fun remove() = OcrWrites.lock.withLock {
        check(!OcrRuntime.hasModelLease()) { "model_busy" }
        check(state().optString("status") !in DownloadRecord.active) { "download_busy" }
        installedDirectory.deleteRecursively()
        staging.deleteRecursively()
    }
}

class ModelDownloadWorker(context: Context, parameters: WorkerParameters) : WatchedWorker(context, parameters) {
    private val allowMobileData = inputData.getBoolean("allowMobileData", false)
    private val network = ModelDownloadNetwork(context, allowMobileData)
    private val transfer = ModelTransfer(network::open)
    private val downloadId = inputData.getString("downloadId")
    /** Set once the download is registered anew, which stops this run: it has said what there is to say. */
    @Volatile private var isReplaced = false
    override fun onStopped() {
        transfer.interrupt()
        OcrRuntime.initialize(applicationContext)
        // Android runs it again by itself, after a lost network as soon as there is one.
        if(isOurs && !isReplaced) OcrRuntime.models.download.report(downloadId,"queued")
        super.onStopped()
    }
    private fun cancelled() = isStopped || !OcrRuntime.models.download.isWanted(downloadId)
    /** Registers the download anew, to run as soon as Android has what it needs, or a little later. */
    private fun registerAgain(hasLostNetwork: Boolean = false): Result = try {
        isReplaced = true
        OcrRuntime.enqueueDownload(hasLostNetwork).result.get()
        Result.success()
    } catch (_: Exception) {
        isReplaced = false
        Result.retry()
    }
    override fun await(): Result? {
        val hadPause = runAttemptCount > 0 || inputData.getBoolean("paused", false)
        return when (awaitNetwork(hadPause, network::isConnected, ::cancelled) { Thread.sleep(it) }) {
            NetworkLook.THERE -> null
            NetworkLook.REGISTER_AGAIN -> registerAgain()
            NetworkLook.OVER -> Result.success()
        }
    }
    override fun perform(): Result {
        val pack = OcrRuntime.models
        val download = pack.download
        if (pack.installed()) return Result.success()
        val started = System.currentTimeMillis()
        return try {
            if (isStopped || !download.report(downloadId, "downloading")) return Result.success()
            // cancelled() re-reads download.json; once a second is plenty for a 64 KB loop.
            var checkedAt = 0L
            fun stopped(): Boolean {
                val now = System.currentTimeMillis()
                if (isStopped || now-started > 8*60*1000) return true
                if (now-checkedAt < 1000) return false
                checkedAt = now
                // Android ends the run too, but before Android 9 not for every such network.
                if (network.hasLeftWifi()) throw IOException("wifi_required")
                return cancelled()
            }
            for (spec in pack.files) transfer.download(spec, File(pack.staging, spec.name), ::stopped)
            if (isStopped || !download.report(downloadId, "verifying")) return Result.success()
            pack.install(downloadId)
            Result.success()
        } catch (_: CancellationException) {
            if (cancelled()) Result.success() else {
                download.report(downloadId, "queued"); Result.retry()
            }
        } catch (error: Exception) {
            val code = codeOf(error)
            if (cancelled()) Result.success() else when (meaningOf(code, network::isConnected)) {
                FailureMeaning.NO_TRY -> { download.report(downloadId, "queued"); registerAgain(hasLostNetwork = true) }
                // Registered for Wi-Fi as it is, Android sees one where the app finds none: not again at once.
                FailureMeaning.NO_WIFI -> { download.report(downloadId, "queued"); Result.retry() }
                FailureMeaning.COUNTS ->
                    if (download.fail(downloadId, code)) Result.retry() else Result.failure()
            }
        }
    }
}

/** The code the app words for [error]; a failed connection's own message is English. */
internal fun codeOf(error: Exception): String? = when (error) {
    is java.net.SocketException, is java.net.SocketTimeoutException,
    is java.net.UnknownHostException, is javax.net.ssl.SSLException -> "network_error"
    else -> error.message
}

internal enum class FailureMeaning { NO_TRY, NO_WIFI, COUNTS }

/** What a try means that failed with the code [error]. One that reached nobody says nothing
 * of the download while there is no network, as in _isPhoneOffline of server_download_work.dart. */
internal fun meaningOf(error: String?, isConnected: () -> Boolean): FailureMeaning = when (error) {
    "wifi_required" -> FailureMeaning.NO_WIFI
    "network_unavailable" -> FailureMeaning.NO_TRY
    "network_error" -> if (isConnected()) FailureMeaning.COUNTS else FailureMeaning.NO_TRY
    else -> FailureMeaning.COUNTS
}

/** [state] of the model as the app shows it: a download without a yes to mobile data waits for
 * Wi-Fi while there is none. Android starts no run then that could say so. */
internal fun shownState(state: JSONObject, isOnWifi: () -> Boolean): JSONObject =
    if (state.optString("status") !in setOf("queued", "downloading", "paused") ||
        state.optBoolean("allowMobileData") || isOnWifi()) state
    else state.put("status", "queued").put("error", "wifi_required")
