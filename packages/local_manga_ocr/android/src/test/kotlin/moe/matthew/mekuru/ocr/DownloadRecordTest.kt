package moe.matthew.mekuru.ocr

import androidx.work.NetworkType
import org.json.JSONObject
import org.junit.*
import org.junit.Assert.*
import java.io.File
import java.nio.file.Files

class DownloadRecordTest {
    private lateinit var root: File
    private lateinit var file: File
    private lateinit var record: DownloadRecord
    @Before fun setup() {
        root=Files.createTempDirectory("download-record-test").toFile()
        file=File(root,"download.json")
        record=DownloadRecord(file)
    }
    @After fun cleanup() { root.deleteRecursively() }
    private fun begin(allowMobileData: Boolean=false): String {
        record.begin(allowMobileData); return record.read().getString("downloadId")
    }
    private val status get()=record.read().optString("status")
    private val error get()=record.read().stringOrNull("error")
    @Test fun aRunSavesHowFarItIs() {
        val id=begin(allowMobileData=true)
        assertTrue(record.isWanted(id))
        assertTrue(record.report(id,"downloading"))
        assertEquals("downloading",status)
        assertTrue(record.read().getBoolean("allowMobileData"))
        assertTrue(record.report(id,"installed"))
        assertFalse(record.isWanted(id))
    }
    @Test fun aCancelledDownloadIsNotBroughtBackByItsRun() {
        val id=begin()
        record.report(id,"downloading")
        record.forget()
        assertFalse(record.isWanted(id))
        assertFalse(record.report(id,"queued"))
        assertFalse(record.fail(id,"network_error"))
        assertFalse(file.exists())
    }
    @Test fun aRunOfAnEarlierDownloadSavesNothing() {
        val old=begin()
        val id=begin()
        assertFalse(record.isWanted(old))
        assertFalse(record.report(old,"queued"))
        assertFalse(record.fail(old,"network_error"))
        assertEquals("queued",status); assertNull(error)
        assertTrue(record.isWanted(id))
    }
    @Test fun theFourthFailureIsTheLastAlsoWhenEachHasItsOwnProcess() {
        val id=begin()
        for(pause in listOf(60L,120L,240L)) {
            record=DownloadRecord(file)
            record.report(id,"downloading")
            assertTrue(record.fail(id,"network_error"))
            assertEquals("queued",status); assertEquals("network_error",error)
            assertEquals(pause,record.pauseSeconds())
        }
        record=DownloadRecord(file)
        record.report(id,"downloading")
        assertFalse(record.fail(id,"network_error"))
        assertEquals("failed",status); assertEquals("network_error",error)
        assertFalse(record.isWanted(id))
    }
    @Test fun aRunThatWasStoppedIsNoFailure() {
        val id=begin()
        assertEquals(30L,record.pauseSeconds())
        repeat(5) { record.report(id,"downloading"); record.report(id,"queued") }
        assertEquals(30L,record.pauseSeconds())
        assertTrue(record.fail(id,"network_error"))
    }
    @Test fun aNewTapStartsTheCountOver() {
        val id=begin()
        repeat(4) { record.fail(id,"network_error") }
        assertTrue(record.fail(begin(),"network_error"))
    }
    @Test fun aFullDiskIsNotTriedAgain() {
        assertFalse(record.fail(begin(),"insufficient_storage"))
        assertEquals("failed",status); assertEquals("insufficient_storage",error)
    }
    private fun networkOfTheNextRun()=downloadRequest(record).workSpec.constraints.requiredNetworkType
    @Test fun aDownloadWithoutAYesToMobileDataIsRegisteredForWifiFromItsFirstRunOn() {
        // All that can be asked for before Android 9, which these tests count as.
        val id=begin()
        assertEquals(NetworkType.UNMETERED,networkOfTheNextRun())
        record.report(id,"downloading")
        record.fail(id,"network_error")
        assertEquals(NetworkType.UNMETERED,networkOfTheNextRun())
        assertFalse(downloadRequest(record).workSpec.input.getBoolean("allowMobileData",true))
    }
    @Test fun theRunAfterALostNetworkComesAfterAShortPauseAndKnowsIt() {
        begin()
        val paused=downloadRequest(record,hasLostNetwork=true).workSpec
        assertEquals(10_000L,paused.initialDelay)
        assertTrue(paused.input.getBoolean("paused",false))
        val next=downloadRequest(record).workSpec
        assertEquals(0L,next.initialDelay)
        assertFalse(next.input.getBoolean("paused",true))
    }
    @Test fun aDownloadWithAYesTakesAnyNetwork() {
        begin(allowMobileData=true)
        assertEquals(NetworkType.CONNECTED,networkOfTheNextRun())
        assertTrue(downloadRequest(record).workSpec.input.getBoolean("allowMobileData",false))
    }
    @Test fun aDownloadThatAnOlderMekuruSavedWaitsForWifi() {
        file.writeText(JSONObject().put("status","paused").put("downloadId","old").toString())
        assertEquals(NetworkType.UNMETERED,networkOfTheNextRun())
    }
    @Test fun aDownloadThatAnOlderMekuruSavedGoesOn() {
        file.writeText(JSONObject().put("status","paused").put("downloadId","old").toString())
        assertTrue(record.isWanted("old"))
        assertEquals(30L,record.pauseSeconds())
        assertTrue(record.report("old","downloading"))
        assertTrue(record.fail("old","network_error"))
    }
}
