package moe.matthew.mekuru.ocr

import androidx.work.NetworkType
import org.json.JSONObject
import java.io.File
import java.util.UUID
import kotlin.concurrent.withLock

/** The download of the model that somebody asked for, as download.json holds it. It can
 * take several runs and processes. Each run has the id that was made at the tap: once
 * the download was cancelled, or another one was begun, nothing that it reports is saved. */
class DownloadRecord(private val file: File) {
    fun read(): JSONObject = OcrWrites.lock.withLock {
        try { JSONObject(file.readText()) } catch (_: Exception) { JSONObject() }
    }
    fun begin(allowMobileData: Boolean) = OcrWrites.lock.withLock {
        OcrWrites.atomic(file, JSONObject().put("status", "queued")
            .put("downloadId", UUID.randomUUID().toString())
            .put("allowMobileData", allowMobileData).toString())
    }
    /** Cancelled or removed. Unlike a status that says so, it needs no space on the disk. */
    fun forget() { OcrWrites.lock.withLock { file.delete() } }
    /** Whether the download [id] is the one that is still to be done. */
    fun isWanted(id: String?): Boolean = read().let {
        it.optString("downloadId") == id && it.optString("status") in unfinished
    }
    /** Saves how far the run of [id] is. False, and nothing saved, if it isn't wanted. */
    fun report(id: String?, status: String, error: String? = null): Boolean =
        save(id) { put("status", status).put("error", error) }
    /** Saves that a try has failed. False when no other one follows: after the fourth,
     * however many processes they were in, and on a full disk at once. */
    fun fail(id: String?, error: String?): Boolean = OcrWrites.lock.withLock {
        val failures = read().optInt("failures") + 1
        val again = failures < 4 && error != "insufficient_storage"
        save(id) {
            put("status", if (again) "queued" else "failed").put("error", error).put("failures", failures)
        } && again
    }
    private fun save(id: String?, change: JSONObject.() -> Unit): Boolean = OcrWrites.lock.withLock {
        // put drops a key whose value is null.
        isWanted(id).also { if (it) OcrWrites.atomic(file, read().apply(change).toString()) }
    }
    /** What the next run needs. One that found no Wi-Fi no longer tries on mobile data. */
    fun network(): NetworkType =
        if (read().optString("error") == "wifi_required") NetworkType.UNMETERED else NetworkType.CONNECTED
    /** The pause after the next failure. WorkManager doubles it for the work that it knows,
     * and what the next process registers begins where that was. */
    fun pauseSeconds(): Long = 30L shl read().optInt("failures")
    companion object {
        val active = setOf("queued", "downloading", "verifying")
        /** An older Mekuru saved "paused" for one that Android had stopped. */
        val unfinished = active + "paused"
    }
}
