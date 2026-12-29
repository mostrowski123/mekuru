package moe.matthew.mekuru.ocr

import android.app.ApplicationExitInfo
import android.app.NotificationManager
import android.content.Context
import androidx.work.*
import org.json.JSONObject
import java.io.File
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicBoolean
import kotlin.concurrent.withLock

object OcrRuntime {
    lateinit var store: OcrStore
        private set
    lateinit var models: ModelPack
        private set
    lateinit var context: Context
        private set
    private var initialized=false
    val workerRunning=AtomicBoolean(false)
    @Volatile var currentId: String?=null
    @Volatile var engine: PageOcrEngine?=null
    @Synchronized fun initialize(ctx: Context) {
        if(initialized) return
        context=ctx.applicationContext
        store=OcrStore(File(context.filesDir,"local_manga_ocr/jobs"))
        models=ModelPack(context)
        // Of a run that the last process took down. The next one shows it again.
        context.getSystemService(NotificationManager::class.java).cancel(OcrJobWorker.NOTIFICATION)
        val waiting=store.recover(::endedByUser)
        initialized=true
        if(waiting) enqueueScan(ExistingWorkPolicy.REPLACE)
        if(models.state().optString("status") in DownloadRecord.unfinished) enqueueDownload()
    }
    private fun endedByUser(writtenAt: Long)=endedByUser(
        processExits(context).map { ProcessExit(it.processName,it.timestamp,it.reason) },context.packageName,writtenAt)
    /** Set while the device speed test holds an engine: downloads, removal and
     * jobs then wait for it exactly as they wait for a running job. */
    @Volatile var benchmarking=false
    fun hasModelLease()=workerRunning.get() || currentId!=null || benchmarking
    /** APPEND: a start that lands while a worker is finishing runs after it. No
     * expedited work: below API 31 that would bring back a foreground service. */
    fun startWorker() { enqueueScan(ExistingWorkPolicy.APPEND_OR_REPLACE).result.get() }
    /** LINEAR: Android ends a run after ten minutes, and the pause that WorkManager then
     * counts from the start is long over. Doubled each time, it would outgrow a long scan. */
    private fun enqueueScan(policy: ExistingWorkPolicy) = WorkManager.getInstance(context)
        .enqueueUniqueWork(JOBS,policy,WatchedWorker.request<OcrJobWorker>()
            .setBackoffCriteria(BackoffPolicy.LINEAR,30,TimeUnit.SECONDS).build())
    fun startDownload(allowMobileData: Boolean) {
        models.download.begin(allowMobileData)
        enqueueDownload().result.get()
    }
    /** Registers the download that is saved, in place of any other. */
    internal fun enqueueDownload(hasLostNetwork: Boolean=false): Operation = WorkManager.getInstance(context)
        .enqueueUniqueWork(DOWNLOAD,ExistingWorkPolicy.REPLACE,downloadRequest(models.download,hasLostNetwork))
    fun cancelDownload() {
        models.download.forget()
        WorkManager.getInstance(context).cancelUniqueWork(DOWNLOAD).result.get()
    }
    fun removeModels() { models.remove(); cancelDownload() }
    private const val JOBS="mekuru_local_ocr_jobs"
    private const val DOWNLOAD="mekuru_local_ocr_models"
    fun requestStop(id: String,cancel: Boolean) = OcrWrites.lock.withLock {
        val job=store.read(id)
        val status=job.getString("status")
        if(status !in OcrStore.active) {
            if(cancel && status in setOf("paused","failed","completedWithErrors")) store.transition(id,"cancelled")
            return@withLock
        }
        if(id==currentId) {
            store.transition(id,if(cancel) "cancelling" else "pausing")
            engine?.cancel()
        } else store.transition(id,if(cancel) "cancelled" else "paused")
    }
    /** Ends all work for a restore, which then cancels what WorkManager has. */
    fun quiesce() {
        quiesce(store,{ requestStop(it,false) }) {
            if(models.state().optString("status") in DownloadRecord.unfinished) cancelDownload()
        }
        // Never hold the cache lock while awaiting resource release.
        val deadline=System.nanoTime()+30_000_000_000L
        while(workerRunning.get() && System.nanoTime()<deadline) Thread.sleep(25)
        check(!workerRunning.get()) { "ocr_still_stopping" }
    }
    fun checkedCache(path: String): File {
        val file=File(path).canonicalFile
        val root=File(context.applicationInfo.dataDir).canonicalPath+File.separator
        require(file.path.startsWith(root)) { "invalid_cache_path" }
        require(file.name=="pages_cache.json") { "invalid_cache_path" }
        return file
    }
}

class ProcessExit(val process: String?,val at: Long,val reason: Int)

/** Whether the user ended the run of a scan whose journal was last written at [writtenAt],
 * by swiping Mekuru away or updating it: it then goes on. After a crash or a kill for lack
 * of memory it would only do the same again. The process that ran it is the first [process]
 * to end after that write. There is none when the phone restarted, as Android doesn't
 * record that. [exits] are the newest first. */
fun endedByUser(exits: List<ProcessExit>,process: String,writtenAt: Long)=
    exits.lastOrNull { it.process==process && it.at>=writtenAt }?.reason in
        setOf(ApplicationExitInfo.REASON_USER_REQUESTED,ApplicationExitInfo.REASON_PACKAGE_UPDATED)

/** Pauses every scan in [store], one on the phone with [requestStop], and then ends the
 * download: that fails when WorkManager's database does, and would keep the scans going. */
internal fun quiesce(store: OcrStore,requestStop: (String)->Unit,endDownload: ()->Unit) {
    for(job in store.all().filter { it.optString("backend")=="remote" && it.getString("status") in OcrStore.active }) {
        store.transition(job.getString("id"),"paused","interrupted")
    }
    for(job in store.all().filter { it.optString("backend")=="onDevice" && it.getString("status") in OcrStore.active }) {
        requestStop(job.getString("id"))
    }
    endDownload()
}

/** The next run of the saved [download]. It is Android that holds it to the network that was
 * agreed to: it starts no run on another, and ends one when the traffic moves to another.
 * After a run that has just lost its network ([hasLostNetwork]) it comes a little later, as
 * _untilDozeCounts in lib/core/services/watched_job.dart says. */
internal fun downloadRequest(download: DownloadRecord,hasLostNetwork: Boolean=false)=download.read().let { saved ->
    val allowMobileData=saved.optBoolean("allowMobileData")
    WatchedWorker.request<ModelDownloadWorker>()
        .setInputData(workDataOf("downloadId" to saved.optString("downloadId"),
            "allowMobileData" to allowMobileData,"paused" to hasLostNetwork))
        .setInitialDelay(if(hasLostNetwork) UNTIL_DOZE_COUNTS_S else 0,TimeUnit.SECONDS)
        .setBackoffCriteria(BackoffPolicy.EXPONENTIAL,download.pauseSeconds(),TimeUnit.SECONDS)
        .setConstraints(ModelDownloadNetwork.constraints(allowMobileData)).build()
}
