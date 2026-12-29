package moe.matthew.mekuru.ocr

import android.content.Context
import androidx.work.*
import java.util.UUID
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit

/** Work that goes on when Mekuru is swiped away. The swipe kills the process and the run
 * in it, and the work is then lost in one of the two ways that WatchedJob
 * (lib/core/services/watched_job.dart) describes. Against the first, each process
 * registers anew what is left ([OcrRuntime.initialize]), and a run that an older one
 * registered does nothing. Against the second, a job is always due soon while a run goes
 * on: the watch. */
abstract class WatchedWorker(context: Context,parameters: WorkerParameters) : Worker(context,parameters) {
    /** Whether this process registered the run. */
    protected val isOurs get()=process in tags
    /** Waits for what the run needs. Its result ends the run, and null lets it begin. */
    protected open fun await(): Result?=null
    protected abstract fun perform(): Result
    final override fun doWork(): Result {
        OcrRuntime.initialize(applicationContext)
        if(!isOurs) return Result.success()
        // Not in the lock, as another run can go on meanwhile, and without a watch, which
        // would wake the phone for nothing.
        await()?.let { return it }
        // One at a time. The run that Android ended can still be winding down when the next
        // comes, and that one waits: a retry would only come a minute or more later.
        synchronized(lock) {
            if(isStopped) return Result.success()
            val work=WorkManager.getInstance(applicationContext)
            val timer=Executors.newSingleThreadScheduledExecutor()
            timer.scheduleWithFixedDelay({
                work.enqueueUniqueWork(WATCH,ExistingWorkPolicy.REPLACE,
                    OneTimeWorkRequestBuilder<OcrWatchWorker>().setInitialDelay(45,TimeUnit.SECONDS).build())
            },0,15,TimeUnit.SECONDS)
            try { return perform() } finally { timer.shutdown(); work.cancelUniqueWork(WATCH) }
        }
    }
    companion object {
        private const val WATCH="mekuru_local_ocr_watch"
        private val lock=Any()
        val process=UUID.randomUUID().toString()
        /** Every request for one is made here, so that none lacks its process. */
        inline fun <reified W: WatchedWorker> request()=OneTimeWorkRequestBuilder<W>().addTag(process)
    }
}

/** The watch: starting the process is all it has to do, see [WatchedWorker]. */
class OcrWatchWorker(context: Context,parameters: WorkerParameters) : Worker(context,parameters) {
    override fun doWork(): Result { OcrRuntime.initialize(applicationContext); return Result.success() }
}

private const val LOOKS_FOR_NETWORK=240
private const val LOOK_FOR_NETWORK_EVERY_MS=2000L
internal const val UNTIL_DOZE_COUNTS_S=10L

internal enum class NetworkLook { THERE,REGISTER_AGAIN,OVER }

/** Waits for a network, by the rule of WatchedJob.run (lib/core/services/watched_job.dart),
 * which has the reasons. While the process lives, WorkManager starts a run itself, before
 * Android does, and in the background Mekuru has a network only while Android runs a job of
 * it. So the run waits, and leaves the job that Android has alone. After a pause
 * ([hadPause]) Android comes late, and such a run is registered again without one. So is a
 * run that has waited for eight minutes. [sleep] is what goes by between two looks. */
internal fun awaitNetwork(hadPause: Boolean,isConnected: ()->Boolean,isOver: ()->Boolean,
                          sleep: (Long)->Unit): NetworkLook {
    var looks=0
    while(true) {
        if(isOver()) return NetworkLook.OVER
        if(isConnected()) return NetworkLook.THERE
        if(hadPause || looks++==LOOKS_FOR_NETWORK) return NetworkLook.REGISTER_AGAIN
        sleep(LOOK_FOR_NETWORK_EVERY_MS)
    }
}
