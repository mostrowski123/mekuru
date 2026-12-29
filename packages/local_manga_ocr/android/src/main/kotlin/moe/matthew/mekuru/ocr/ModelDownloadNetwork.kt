package moe.matthew.mekuru.ocr

import android.content.Context
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkInfo
import android.net.NetworkRequest
import android.os.Build
import androidx.work.Constraints
import androidx.work.NetworkType
import java.io.IOException
import java.net.HttpURLConnection
import java.net.URL

/** The network that one download may use: with [allowMobileData], the answer to the question
 * about mobile data, any, and else only Wi-Fi that isn't metered. A connection opened on Wi-Fi
 * ends with that, but not one through a VPN, which can go on over mobile data. So Android is
 * asked to run the download on Wi-Fi alone ([constraints]), and the run looks as well
 * ([hasLeftWifi]). What a VPN uses, Android includes in what it says of its network. */
class ModelDownloadNetwork(context: Context, private val allowMobileData: Boolean) {
    private val connectivity = context.getSystemService(ConnectivityManager::class.java)

    fun isWifiConnected(): Boolean = connectivity.activeNetwork?.let(::isUnmeteredWifi) == true

    /** Any network at all: false in airplane mode, with Wi-Fi and mobile data both
     * off, and while Android blocks Mekuru, in the background or with the phone asleep
     * (see isConnected in the app's network_status.dart). For a blocked app there is no
     * active network, unless a VPN carries its traffic: then only the state of that
     * tells. activeNetworkInfo would be null for a VPN that doesn't say what it uses. */
    @Suppress("DEPRECATION")
    fun isConnected(): Boolean = connectivity.activeNetwork
        ?.let { isUsable(connectivity.getNetworkInfo(it)?.detailedState) } == true

    /** A VPN carries the traffic (see isOnVpn in the app's network_status.dart). */
    fun isVpn(): Boolean = connectivity.activeNetwork
        ?.let(connectivity::getNetworkCapabilities)
        ?.hasTransport(NetworkCapabilities.TRANSPORT_VPN) == true

    fun open(url: String): HttpURLConnection {
        val network = connectivity.activeNetwork ?: throw IOException("network_unavailable")
        if (!allowMobileData && !isUnmeteredWifi(network)) throw IOException("wifi_required")
        return network.openConnection(URL(url)) as HttpURLConnection
    }

    /** Whether the traffic goes over a network by now that nobody said yes to. */
    fun hasLeftWifi(): Boolean =
        hasLeftWifi(allowMobileData, connectivity.activeNetwork?.let(::isUnmeteredWifi))

    /** Wi-Fi that isn't metered. A phone's hotspot, or a Wi-Fi the user marked
     * metered, costs data like mobile does, so it gets the mobile-data question
     * (like iOS's isUnmetered), and WorkManager's UNMETERED constraint, which
     * Dart downloads started "on Wi-Fi" use, would never run on it. */
    private fun isUnmeteredWifi(network: Network): Boolean =
        connectivity.getNetworkCapabilities(network)?.let {
            it.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) &&
                it.hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_METERED)
        } == true

    companion object {
        /** What Android waits for before it starts a run, and ends it without: any network when
         * that was allowed, else the one that [isUnmeteredWifi] asks for. "Unmetered" alone is
         * also Ethernet and some mobile plans, but no more can be asked for before Android 9. */
        fun constraints(allowMobileData: Boolean): Constraints = Constraints.Builder().run {
            if (allowMobileData) setRequiredNetworkType(NetworkType.CONNECTED)
            else if (Build.VERSION.SDK_INT < 28) setRequiredNetworkType(NetworkType.UNMETERED)
            else setRequiredNetworkRequest(
                NetworkRequest.Builder()
                    .addTransportType(NetworkCapabilities.TRANSPORT_WIFI)
                    .addCapability(NetworkCapabilities.NET_CAPABILITY_NOT_METERED)
                    // These two Android adds to a type of network by itself.
                    .addCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
                    .addCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED)
                    // Also under a VPN, which carries the traffic then.
                    .removeCapability(NetworkCapabilities.NET_CAPABILITY_NOT_VPN)
                    .build(),
                NetworkType.UNMETERED)
        }.build()
    }
}

/** Whether Mekuru can use its active network, of which Android says [state]. Yes when
 * Android can't say, so that nothing waits for ever. */
@Suppress("DEPRECATION")
internal fun isUsable(state: NetworkInfo.DetailedState?) = state != NetworkInfo.DetailedState.BLOCKED

/** Whether a download may not go on: [isOnWifi] is null while there is no network at all, or
 * Android blocks Mekuru, and then the connection itself says so. */
internal fun hasLeftWifi(allowMobileData: Boolean, isOnWifi: Boolean?) = !allowMobileData && isOnWifi == false
