package moe.matthew.mekuru.ocr

import android.net.NetworkInfo.DetailedState
import org.junit.Assert.*
import org.junit.Test

class ModelDownloadNetworkTest {
    @Test fun aNetworkThatIsBlockedForMekuruIsNone() {
        // What Android says of a VPN's network while Mekuru is in the background.
        assertFalse(isUsable(DetailedState.BLOCKED))
        assertTrue(isUsable(DetailedState.CONNECTED))
    }
    @Test fun aNetworkOfWhichAndroidSaysNothingCounts() { assertTrue(isUsable(null)) }
}
