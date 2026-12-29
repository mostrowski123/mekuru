package moe.matthew.mekuru.ocr

import org.json.JSONObject
import org.json.JSONArray
import org.junit.*
import org.junit.Assert.*
import java.io.File
import java.nio.file.Files
import java.util.concurrent.CancellationException
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit

class OcrStoreTest {
    private lateinit var root: File
    private lateinit var cache: File
    private lateinit var store: OcrStore
    @Before fun setup() {
        root=Files.createTempDirectory("ocr-store-test").toFile()
        cache=File(root,"pages_cache.json")
        cache.writeText(JSONObject().put("title","Test").put("imageDirPath",root.path)
            .put("ocrCompleted",false).put("pages",JSONArray((0..3).map {
                JSONObject().put("pageIndex",it).put("imageFileName","page-"+it+".png")
                    .put("imgWidth",100).put("imgHeight",100).put("blocks",JSONArray())
            })).toString())
        store=OcrStore(File(root,"jobs"))
    }
    @After fun cleanup() { root.deleteRecursively() }
    private fun create(replace: Boolean=false,pages: List<Int> = listOf(0,1,2,3),backend: String="onDevice") =
        store.create(JSONObject().put("bookId",1).put("title","Test")
            .put("cachePath",cache.path).put("pages",JSONArray(pages)).put("replace",replace),"model-v1",backend)
    private fun start(job: JSONObject): String {
        val id=job.getString("id"); store.transition(id,"preparing"); store.transition(id,"running"); return id
    }
    /** Runs the job to its end, and says which pages it read. */
    private fun pagesRead(id: String): List<Int> {
        val read=mutableListOf<Int>()
        OcrRunner(store,id).run { _,page,_,_ ->
            read.add(page.getInt("pageIndex")); OcrPageOutput(JSONArray(),"next")
        }
        return read
    }
    @Test fun regionProgressResetsForEachPageAndStopsAfterCancellation() {
        val id=start(create())
        store.phase(id,"detecting",0)
        store.regions(id,0,5); store.regions(id,2,5)
        assertEquals(2,store.read(id).getInt("regionsDone"))
        store.phase(id,"detecting",1)
        assertFalse(store.read(id).has("regionsDone"))
        store.transition(id,"cancelling")
        store.regions(id,3,5)
        assertFalse(store.read(id).has("regionsDone"))
    }
    @Test fun emptyRecognizedPageIsDurablyComplete() {
        val id=start(create())
        store.commit(id,0,JSONArray(),"hash")
        val book=JSONObject(cache.readText())
        assertTrue(OcrStore.pageComplete(book,book.getJSONArray("pages").getJSONObject(0)))
        assertFalse(OcrStore.pageComplete(book,book.getJSONArray("pages").getJSONObject(1)))
        assertFalse(book.getBoolean("ocrCompleted"))
        assertEquals("manga-ocr-1",book.getJSONArray("pages").getJSONObject(0).getJSONObject("ocr").getString("engineVersion"))
    }
    @Test fun legacyMokuroEmptyPagesArePreservedAsComplete() {
        val book=JSONObject(cache.readText()).put("ocrCompleted",true).put("ocrSource","mokuro")
        cache.writeText(book.toString())
        create(true)
        assertTrue(JSONObject(cache.readText()).getJSONArray("pages").objects().all {
            it.getJSONObject("ocr").getBoolean("completed")
        })
    }
    @Test fun deferredRunGoesBackToTheQueueWithItsProgress() {
        val id=create().getString("id")
        OcrRunner(store,id).run { _,page,_,_ ->
            if(page.getInt("pageIndex")==1) throw OcrPause("deferred")
            OcrPageOutput(JSONArray(),"hash")
        }
        val job=store.read(id)
        assertEquals("queued",job.getString("status"))
        assertFalse(job.has("reason"))
        assertEquals("done",job.getJSONObject("outcomes").getString("0"))
        assertFalse(job.getJSONObject("outcomes").has("1"))
    }
    @Test fun aRunThatAndroidEndsInsideAPageGoesBackToTheQueue() {
        val id=create().getString("id")
        // What comes out of the engine once onStopped has cancelled it.
        for(error in listOf(CancellationException("stopped"),OcrPause("runtime_error"))) {
            var ended=false
            OcrRunner(store,id).run({ if(ended) throw OcrPause("deferred") }) { _,_,_,_ -> ended=true; throw error }
            assertEquals("queued",store.read(id).getString("status"))
        }
    }
    @Test fun aFailedEngineIsNamedUnlessTheChecksKnowTheReason() {
        for((found,reason) in listOf(null to "runtime_error","low_memory" to "low_memory")) {
            val id=create().getString("id")
            var failed=false
            OcrRunner(store,id).run({ if(failed && found!=null) throw OcrPause(found) }) { _,_,_,_ ->
                failed=true; throw OcrPause("runtime_error")
            }
            assertEquals("paused",store.read(id).getString("status"))
            assertEquals(reason,store.read(id).getString("reason"))
        }
    }
    @Test fun requeueLeavesAUserPauseAlone() {
        val id=start(create())
        store.transition(id,"pausing")
        assertFalse(store.requeue(id))
        assertEquals("pausing",store.read(id).getString("status"))
    }
    @Test fun recoverKeepsQueuedJobsForTheWorker() {
        val id=create().getString("id")
        store=OcrStore(File(root,"jobs"))
        assertTrue(store.recover { throw AssertionError("No run was interrupted") })
        assertEquals("queued",store.read(id).getString("status"))
    }
    @Test fun leaseThatDiedBeforeItRanIsInterruptedNotQueued() {
        // No worker takes a lease from the queue, and queued it kept the book busy.
        val id=create(backend="remote").getString("id")
        store=OcrStore(File(root,"jobs"))
        assertFalse(store.recover())
        assertEquals("paused",store.read(id).getString("status"))
        assertEquals("interrupted",store.read(id).getString("reason"))
        assertNull(store.activeFor(1))
    }
    @Test fun crashBetweenPageAndJournalIsReconciled() {
        val id=start(create())
        try { store.commit(id,0,JSONArray(),"hash") { throw Error("process died") } } catch(_: Error) {}
        assertFalse(store.read(id).getJSONObject("outcomes").has("0"))
        store=OcrStore(File(root,"jobs")); store.recover()
        val recovered=store.read(id)
        assertEquals("paused",recovered.getString("status"))
        assertEquals("done",recovered.getJSONObject("outcomes").getString("0"))
    }
    @Test fun aSwipedAwayRunGoesOnWithThePagesItHasNot() {
        val id=start(create())
        store.commit(id,0,JSONArray(),"hash")
        File(File(root,"jobs"),"$id.json").setLastModified(5000)
        store=OcrStore(File(root,"jobs"))
        assertTrue(store.recover { writtenAt -> writtenAt==5000L })
        assertEquals("queued",store.read(id).getString("status"))
        assertEquals(listOf(1,2,3),pagesRead(id))
    }
    @Test fun aSwipedAwayRunIsPausedWhenTheDiskIsFull() {
        val id=start(create())
        store=OcrStore(File(root,"jobs")) { _,_ -> throw java.io.IOException("disk full") }
        assertFalse(store.recover { true })
        assertEquals("paused",store.read(id).getString("status"))
        assertEquals("storage_error",store.read(id).getString("reason"))
    }
    @Test fun aSwipedAwayRunThatWasToStopStaysStopped() {
        for((asked,stopped) in listOf("pausing" to "paused","cancelling" to "cancelled")) {
            val id=start(create())
            store.transition(id,asked)
            store=OcrStore(File(root,"jobs"))
            assertFalse(store.recover { true })
            assertEquals(stopped,store.read(id).getString("status"))
        }
    }
    @Test fun aSwipedAwayServerScanWaitsForItsOwnWorker() {
        val id=start(create(backend="remote"))
        assertFalse(store.recover { true })
        // What ensureRemoteLease takes up again.
        assertEquals("paused",store.read(id).getString("status"))
        assertEquals("interrupted",store.read(id).getString("reason"))
    }
    @Test fun duplicatePageCommitDoesNotIncreaseRevision() {
        val id=start(create())
        repeat(2) { store.commit(id,0,JSONArray(),"hash") }
        val page=JSONObject(cache.readText()).getJSONArray("pages").getJSONObject(0)
        assertEquals(1,page.getJSONObject("ocr").getInt("revision"))
    }
    @Test fun cancelledJobCannotPublishLateResult() {
        val id=start(create())
        store.transition(id,"cancelling")
        assertThrows(IllegalStateException::class.java) { store.commit(id,0,JSONArray(),"late") }
        assertFalse(JSONObject(cache.readText()).getJSONArray("pages").getJSONObject(0).has("ocr"))
    }
    @Test fun deletionCannotBeRecreatedByLateResult() {
        val id=start(create()); cache.delete()
        assertThrows(IllegalStateException::class.java) { store.commit(id,0,JSONArray(),"late") }
        assertFalse(cache.exists())
    }
    @Test fun changedBookGenerationRejectsResult() {
        val id=start(create())
        cache.writeText(JSONObject(cache.readText()).put("ocrGeneration","different").toString())
        assertThrows(IllegalStateException::class.java) { store.commit(id,0,JSONArray(),"late") }
    }
    @Test fun onlyOneBackendCanOwnBook() {
        create()
        assertThrows(IllegalArgumentException::class.java) { create() }
    }
    @Test fun invalidPageSelectionDoesNotCreateJob() {
        assertThrows(IllegalArgumentException::class.java) { create(pages=listOf(100)) }
        assertTrue(store.all().isEmpty())
    }
    @Test fun replacementResumeKeepsOriginalTargets() {
        cache.writeText(JSONObject(cache.readText()).put("ocrCompleted",true).toString())
        val job=create(true); val id=start(job)
        store.commit(id,0,JSONArray(),"new")
        store.transition(id,"paused")
        store.resume(id,false)
        assertEquals(listOf(1,2,3),pagesRead(id))
        assertEquals("completed",store.read(id).getString("status"))
    }
    @Test fun threeConsecutiveFailuresStopAndCanRetry() {
        val id=create().getString("id")
        var calls=0
        OcrRunner(store,id).run { _,_,_,_ -> calls++; throw IllegalStateException("unreadable") }
        assertEquals(3,calls); assertEquals("failed",store.read(id).getString("status"))
        store.resume(id,true)
        OcrRunner(store,id).run { _,_,_,_ -> OcrPageOutput(JSONArray(),"ok") }
        assertEquals(4,store.read(id).getJSONObject("outcomes").length())
        assertEquals("completed",store.read(id).getString("status"))
    }
    @Test fun isolatedFailureDoesNotPretendFullCoverage() {
        val id=create().getString("id")
        OcrRunner(store,id).run { _,page,_,_ ->
            if(page.getInt("pageIndex")==1) throw IllegalStateException("bad page")
            OcrPageOutput(JSONArray(),"ok")
        }
        assertEquals("completedWithErrors",store.read(id).getString("status"))
        assertFalse(JSONObject(cache.readText()).getBoolean("ocrCompleted"))
    }
    @Test fun resourcePauseKeepsPendingPage() {
        val id=create().getString("id")
        OcrRunner(store,id).run({ throw OcrPause("low_battery") }) { _,_,_,_ ->
            fail("must not infer"); OcrPageOutput(JSONArray(),"")
        }
        assertEquals("paused",store.read(id).getString("status"))
        assertEquals("low_battery",store.read(id).getString("reason"))
        assertEquals(0,store.read(id).getJSONObject("outcomes").length())
    }
    @Test fun cancellationBetweenRecognitionAndCommitKeepsPageUntouched() {
        val id=create().getString("id")
        val ready=CountDownLatch(1); val release=CountDownLatch(1)
        val thread=Thread {
            OcrRunner(store,id).run { _,_,_,_ ->
                ready.countDown(); release.await(5,TimeUnit.SECONDS)
                OcrPageOutput(JSONArray(),"late")
            }
        }
        thread.start()
        assertTrue(ready.await(5,TimeUnit.SECONDS))
        store.transition(id,"cancelling")
        release.countDown(); thread.join(5000)
        assertFalse(thread.isAlive)
        assertEquals("cancelled",store.read(id).getString("status"))
        assertEquals(0,store.read(id).getJSONObject("outcomes").length())
    }
    @Test fun staleSegmentationCannotOverwriteNewOcrButCropCanMerge() {
        val id=start(create())
        val before=JSONObject(cache.readText())
        val after=before.cloneJson()
        after.getJSONArray("pages").getJSONObject(0)
            .put("blocks",JSONArray(listOf("stale words"))).put("contentBounds",JSONArray(listOf(0,0,80,80)))
        store.commit(id,0,JSONArray(),"new")
        val merged=MangaCacheMerge.merge(JSONObject(cache.readText()),before,after)
        val page=merged.getJSONArray("pages").getJSONObject(0)
        assertEquals(0,page.getJSONArray("blocks").length())
        assertEquals(80,page.getJSONArray("contentBounds").getInt(2))
        assertEquals(id,page.getJSONObject("ocr").getString("jobId"))
    }
    @Test fun invalidTransitionCannotRestartCancelledJob() {
        val id=create().getString("id"); store.transition(id,"cancelled")
        assertThrows(IllegalStateException::class.java) { store.transition(id,"running") }
        assertThrows(IllegalArgumentException::class.java) { store.resume(id,false) }
    }
    @Test fun diskFullAfterPageCommitRemainsResumableWithoutDuplicateReplacement() {
        var full=false
        store=OcrStore(File(root,"jobs")) { f,text ->
            if(full) throw java.io.IOException("disk full") else OcrWrites.atomic(f,text)
        }
        val id=start(create(true))
        full=true
        assertThrows(java.io.IOException::class.java) { store.commit(id,0,JSONArray(),"saved") }
        store.pauseAfterFailure(id,"storage_error")
        assertEquals("paused",store.read(id).getString("status"))
        assertEquals("done",store.read(id).getJSONObject("outcomes").getString("0"))
        full=false
        store.resume(id,false)
        OcrRunner(store,id).run { _,_,_,_ -> OcrPageOutput(JSONArray(),"next") }
        val page=JSONObject(cache.readText()).getJSONArray("pages").getJSONObject(0)
        assertEquals(1,page.getJSONObject("ocr").getInt("revision"))
    }
    @Test fun derivedMergeCannotBypassCancelledRecognitionCommit() {
        val id=start(create())
        val before=JSONObject(cache.readText())
        val after=before.cloneJson()
        after.getJSONArray("pages").getJSONObject(0).put("blocks",
            JSONArray(listOf(JSONObject().put("lines",JSONArray(listOf("late OCR"))).put("words",JSONArray()))))
        store.transition(id,"cancelled")
        val merged=MangaCacheMerge.merge(JSONObject(cache.readText()),before,after)
        assertEquals(0,merged.getJSONArray("pages").getJSONObject(0).getJSONArray("blocks").length())
    }
    @Test fun jsonEquivalenceIgnoresKeyOrderAndNumericRepresentation() {
        assertTrue(jsonEquivalent(JSONObject("""{"a":1,"b":[2]}"""),JSONObject("""{"b":[2.0],"a":1.0}""")))
        assertFalse(jsonEquivalent(JSONObject("""{"a":1}"""),JSONObject("""{"a":2}""")))
    }
    @Test fun startingAJobDropsTheBooksFinishedHistory() {
        val first=create()
        store.transition(first.getString("id"),"preparing")
        store.transition(first.getString("id"),"running")
        store.transition(first.getString("id"),"completed")
        val second=create()
        assertEquals(listOf(second.getString("id")),store.all().map { it.getString("id") })
    }
    @Test fun startingAJobSupersedesAnEarlierPausedRunOfTheSameBook() {
        val first=create()
        store.transition(first.getString("id"),"paused")
        val second=create()
        assertEquals(listOf(second.getString("id")),store.all().map { it.getString("id") })
    }
    @Test fun recoverDropsSupersededHistoryFromOlderInstalls() {
        val first=create()
        store.transition(first.getString("id"),"preparing")
        store.transition(first.getString("id"),"running")
        store.transition(first.getString("id"),"completed")
        // A journal written before the one-entry-per-book rule: a second finished
        // run for the same book, newer than the first.
        val done=store.read(first.getString("id"))
        val legacyId="11111111-1111-1111-1111-111111111111"
        val legacy=JSONObject(done.toString()).put("id",legacyId)
            .put("createdAt",done.optLong("createdAt")+1000)
        File(File(root,"jobs"),"$legacyId.json").writeText(legacy.toString())
        assertEquals(2,store.all().size)
        store.recover()
        assertEquals(listOf(legacyId),store.all().map { it.getString("id") })
    }
    @Test fun recoverKeepsAResumableRunAlongsideTheNewest() {
        val paused=create()
        store.transition(paused.getString("id"),"paused")
        val pausedId=paused.getString("id")
        val newerId="22222222-2222-2222-2222-222222222222"
        val newer=JSONObject(store.read(pausedId).toString()).put("id",newerId)
            .put("status","completed").put("phase","completed")
            .put("createdAt",paused.optLong("createdAt")+1000)
        File(File(root,"jobs"),"$newerId.json").writeText(newer.toString())
        store.recover()
        assertEquals(setOf(pausedId,newerId),store.all().map { it.getString("id") }.toSet())
    }
    @Test fun cancellingRemoteDoesNotCancelPausedLocalJob() {
        val local=create()
        store.transition(local.getString("id"),"paused")
        val remote=store.create(local.cloneJson(),"remote","remote")
        store.cancelBook(1,"remote")
        assertEquals("paused",store.read(local.getString("id")).getString("status"))
        assertEquals("cancelled",store.read(remote.getString("id")).getString("status"))
    }
}
