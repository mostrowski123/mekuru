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
        assertFalse(record.report(old,"queued","wifi_required"))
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
    @Test fun aRunThatWasStoppedOrFoundNoWifiIsNoFailure() {
        val id=begin()
        assertEquals(30L,record.pauseSeconds())
        repeat(5) { record.report(id,"downloading"); record.report(id,"queued"); record.report(id,"queued","wifi_required") }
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
    @Test fun onlyADownloadThatFoundNoWifiWaitsForIt() {
        val id=begin()
        assertEquals(NetworkType.CONNECTED,record.network())
        record.report(id,"queued","wifi_required")
        assertEquals(NetworkType.UNMETERED,record.network())
        record.report(id,"downloading")
        assertEquals(NetworkType.CONNECTED,record.network())
    }
    @Test fun aDownloadThatAnOlderMekuruSavedGoesOn() {
        file.writeText(JSONObject().put("status","paused").put("downloadId","old").toString())
        assertTrue(record.isWanted("old"))
        assertEquals(30L,record.pauseSeconds())
        assertTrue(record.report("old","downloading"))
        assertTrue(record.fail("old","network_error"))
    }
}
