package moe.matthew.mekuru.ocr

import android.app.ActivityManager
import android.app.ApplicationExitInfo
import android.content.Context
import android.os.Build
import org.json.JSONArray
import org.json.JSONObject
import java.io.File

/** Why the last processes of this app ended, the newest first. Empty before Android 11,
 * which doesn't say, and on phones that throw when they are asked. */
fun processExits(context: Context): List<ApplicationExitInfo> =
    if(Build.VERSION.SDK_INT<30) emptyList() else try {
        context.getSystemService(ActivityManager::class.java).getHistoricalProcessExitReasons(null,0,0)
    } catch(_: RuntimeException) { emptyList() }

/** Opt-in troubleshooting. No book text, paths, account data, or uploads. */
object OcrDiagnostics {
    fun read(): JSONObject {
        val context=OcrRuntime.context
        val manager=context.getSystemService(ActivityManager::class.java)
        val memory=ActivityManager.MemoryInfo().also(manager::getMemoryInfo)
        val exits=JSONArray()
        for(exit in processExits(context).take(5)) {
            exits.put(JSONObject().put("timestamp",exit.timestamp).put("reason",exit.reason)
                .put("status",exit.status).put("pssKb",exit.pss).put("rssKb",exit.rss)
                .put("description",exit.description))
        }
        val latest=File(context.noBackupFilesDir,"local_manga_ocr/last-diagnostics.json")
        return JSONObject().put("device",Build.MANUFACTURER+" "+Build.MODEL)
            .put("sdk",Build.VERSION.SDK_INT).put("abis",JSONArray(Build.SUPPORTED_ABIS.toList()))
            .put("modelVersion",OcrRuntime.models.version).put("engineVersion","manga-ocr-1")
            .put("availableMemoryBytes",memory.availMem).put("lowMemory",memory.lowMemory)
            .put("processExits",exits)
            .put("lastPage",if(latest.isFile) JSONObject(latest.readText()) else JSONObject.NULL)
    }
    fun record(stats: JSONObject) {
        if(!BuildConfig.DEBUG) return
        try { OcrWrites.atomic(File(OcrRuntime.context.noBackupFilesDir,
            "local_manga_ocr/last-diagnostics.json"),stats.toString()) }
        catch(_: Exception) { /* Diagnostic IO must never fail OCR. */ }
    }
}
