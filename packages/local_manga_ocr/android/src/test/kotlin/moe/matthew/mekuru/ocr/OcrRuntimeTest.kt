package moe.matthew.mekuru.ocr

import android.app.ApplicationExitInfo
import org.json.JSONArray
import org.json.JSONObject
import org.junit.Assert.*
import org.junit.Test
import java.io.File
import java.nio.file.Files

class OcrRuntimeTest {
    @Test fun speedTestHoldsTheModelLease() {
        assertFalse(OcrRuntime.hasModelLease())
        OcrRuntime.benchmarking=true
        try { assertTrue(OcrRuntime.hasModelLease()) } finally { OcrRuntime.benchmarking=false }
        assertFalse(OcrRuntime.hasModelLease())
    }
    @Test fun aDownloadThatCannotBeEndedKeepsNoScanFromBeingPaused() {
        val root=Files.createTempDirectory("ocr-runtime-test").toFile()
        try {
            val cache=File(root,"pages_cache.json")
            cache.writeText(JSONObject().put("pages",JSONArray().put(JSONObject().put("pageIndex",0)
                .put("imageFileName","1.png").put("blocks",JSONArray()))).toString())
            val store=OcrStore(File(root,"jobs"))
            fun scan(bookId: Int,backend: String)=store.create(JSONObject().put("bookId",bookId).put("title","Test")
                .put("cachePath",cache.path).put("pages",JSONArray(listOf(0))),"v1",backend).getString("id")
            val onServer=scan(1,"remote")
            val onPhone=scan(2,"onDevice")
            assertThrows(IllegalStateException::class.java) {
                quiesce(store,{ store.transition(it,"paused") }) { error("WorkManager's database is full") }
            }
            for(id in listOf(onServer,onPhone)) assertEquals("paused",store.read(id).getString("status"))
        } finally { root.deleteRecursively() }
    }
    private val swipe=ApplicationExitInfo.REASON_USER_REQUESTED
    private val crash=ApplicationExitInfo.REASON_CRASH
    private fun exit(at: Long,reason: Int,name: String="mekuru")=ProcessExit(name,at,reason)
    /** The scan's journal was last written at 100. The exits are the newest first, as Android gives them. */
    private fun goesOn(vararg exits: ProcessExit)=endedByUser(exits.toList(),"mekuru",100)
    @Test fun aScanGoesOnAfterItsOwnProcessWasSwipedAway() {
        assertTrue(goesOn(exit(101,swipe)))
        assertTrue(goesOn(exit(100,swipe),exit(50,crash)))
        assertTrue(goesOn(exit(101,ApplicationExitInfo.REASON_PACKAGE_UPDATED)))
    }
    @Test fun aScanThatARebootEndedIsPausedWhateverCameBefore() {
        assertFalse(goesOn())
        assertFalse(goesOn(exit(99,swipe)))
    }
    @Test fun aScanWhoseProcessCrashedIsPausedAlsoWhenALaterOneWasSwipedAway() {
        assertFalse(goesOn(exit(101,crash)))
        assertFalse(goesOn(exit(200,swipe),exit(101,crash)))
        assertFalse(goesOn(exit(101,ApplicationExitInfo.REASON_LOW_MEMORY)))
    }
    @Test fun aLaterCrashOfAProcessThatDidNotScanDoesNotCount() {
        assertTrue(goesOn(exit(200,crash),exit(101,swipe)))
    }
    @Test fun otherProcessesOfTheAppDoNotCount() {
        assertFalse(goesOn(exit(101,swipe,"mekuru:other")))
        assertTrue(goesOn(exit(102,swipe),exit(101,crash,"mekuru:other")))
    }
}
