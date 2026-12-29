package moe.matthew.mekuru.ocr

import android.app.ApplicationExitInfo
import org.junit.Assert.*
import org.junit.Test

class OcrRuntimeTest {
    @Test fun speedTestHoldsTheModelLease() {
        assertFalse(OcrRuntime.hasModelLease())
        OcrRuntime.benchmarking=true
        try { assertTrue(OcrRuntime.hasModelLease()) } finally { OcrRuntime.benchmarking=false }
        assertFalse(OcrRuntime.hasModelLease())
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
