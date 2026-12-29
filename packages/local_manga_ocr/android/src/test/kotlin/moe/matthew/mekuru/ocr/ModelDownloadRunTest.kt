package moe.matthew.mekuru.ocr

import org.json.JSONObject
import org.junit.Assert.*
import org.junit.Test
import java.io.IOException
import java.net.SocketException

/** What a run of the model's download does without a network, as the jobs in Dart do
 * (test/core/services/watched_job_test.dart). */
class ModelDownloadRunTest {
    private var waited=0L
    private fun look(hadPause: Boolean=false,isOver: ()->Boolean={ false },isConnected: ()->Boolean) =
        awaitNetwork(hadPause,isConnected,isOver) { waited+=it }
    @Test fun aRunWaitsForANetworkBeforeItBegins() {
        assertEquals(NetworkLook.THERE,look { waited>=10_000 })
        assertEquals(10_000L,waited)
    }
    @Test fun aRunThatHasOneBeginsAtOnceAlsoAfterAPause() {
        assertEquals(NetworkLook.THERE,look { true })
        assertEquals(NetworkLook.THERE,look(hadPause=true) { true })
        assertEquals(0L,waited)
    }
    @Test fun aRunAfterAPauseIsRegisteredAgainWithoutOne() {
        assertEquals(NetworkLook.REGISTER_AGAIN,look(hadPause=true) { false })
        assertEquals(0L,waited)
    }
    @Test fun aRunThatHasWaitedForEightMinutesIsRegisteredAgain() {
        assertEquals(NetworkLook.REGISTER_AGAIN,look { false })
        assertEquals(8*60*1000L,waited)
    }
    @Test fun aRunThatIsStoppedOrCancelledWaitsNoLonger() {
        assertEquals(NetworkLook.OVER,look(isOver={ waited>=4000 }) { false })
        assertEquals(4000L,waited)
    }
    private fun meaning(error: String?,isConnected: Boolean)=meaningOf(error) { isConnected }
    @Test fun aTryThatReachedNobodyWithoutANetworkIsNone() {
        assertEquals(FailureMeaning.NO_TRY,meaning("network_error",isConnected=false))
        // There was none when the connection was to be opened, whatever there is now.
        assertEquals(FailureMeaning.NO_TRY,meaning("network_unavailable",isConnected=true))
    }
    @Test fun aTryCountsThatFailedWithANetworkOrForAnotherReason() {
        assertEquals(FailureMeaning.COUNTS,meaning("network_error",isConnected=true))
        for(error in listOf("download_http_404","download_hash_mismatch","insufficient_storage",null)) {
            assertEquals(FailureMeaning.COUNTS,meaning(error,isConnected=false))
        }
    }
    @Test fun aTryThatFoundNoWifiIsNoFailure() {
        for(isConnected in listOf(true,false)) assertEquals(FailureMeaning.NO_WIFI,meaning("wifi_required",isConnected))
    }
    @Test fun aRunEndsWhenItsTrafficLeavesTheWifiThatWasAgreedTo() {
        assertTrue(hasLeftWifi(allowMobileData=false,isOnWifi=false))
        assertFalse(hasLeftWifi(allowMobileData=false,isOnWifi=true))
        assertFalse(hasLeftWifi(allowMobileData=true,isOnWifi=false))
        // No network at all, as when Android blocks Mekuru: the connection says so itself.
        assertFalse(hasLeftWifi(allowMobileData=false,isOnWifi=null))
    }
    private fun shown(status: String,allowMobileData: Boolean=false,isOnWifi: Boolean=false)=shownState(
        JSONObject().put("status",status).put("allowMobileData",allowMobileData).put("error","network_error")) { isOnWifi }
    @Test fun aDownloadThatMayNotUseTheNetworkThereIsSaysThatItWaitsForWifi() {
        // Whatever its last run saved: Android starts none that could say it.
        for(status in listOf("queued","downloading","paused")) {
            assertEquals("queued",shown(status).getString("status"))
            assertEquals("wifi_required",shown(status).getString("error"))
        }
    }
    @Test fun anyOtherStateIsShownAsItIs() {
        for(state in listOf(shown("downloading",isOnWifi=true),shown("downloading",allowMobileData=true))) {
            assertEquals("downloading",state.getString("status"))
            assertEquals("network_error",state.getString("error"))
        }
        for(status in listOf("verifying","installed","failed")) assertEquals(status,shown(status).getString("status"))
    }
    @Test fun aConnectionThatAndroidCutsIsANetworkError() {
        assertEquals("network_error",codeOf(SocketException("Software caused connection abort")))
        assertEquals("network_unavailable",codeOf(IOException("network_unavailable")))
    }
}
