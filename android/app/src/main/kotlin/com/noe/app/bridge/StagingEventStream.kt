package com.noe.app.bridge

import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.EventChannel
import org.json.JSONObject

/**
 * Foreground-only `EventChannel("com.noe.app/staging_events")` broadcaster (`ARCHITECTURE.md §5.2`).
 * Never wakes or starts a FlutterEngine when app is closed.
 */
object StagingEventStream : EventChannel.StreamHandler {
    private val mainHandler = Handler(Looper.getMainLooper())

    @Volatile
    private var sink: EventChannel.EventSink? = null

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        sink = events
    }

    override fun onCancel(arguments: Any?) {
        sink = null
    }

    fun emitStagingInserted(
        parseStatus: String,
        stagingId: Long,
        packageName: String,
        timestamp: Long = System.currentTimeMillis(),
    ) {
        val activeSink = sink ?: return
        val payload = JSONObject().apply {
            put("eventType", "staging_inserted")
            put("parseStatus", parseStatus)
            put("stagingId", stagingId)
            put("packageName", packageName)
            put("timestamp", timestamp)
        }.toString()
        mainHandler.post { runCatching { activeSink.success(payload) } }
    }

    fun emitListenerHealthChanged(
        serviceConnected: Boolean,
        timestamp: Long = System.currentTimeMillis(),
    ) {
        val activeSink = sink ?: return
        val payload = JSONObject().apply {
            put("eventType", "listener_health_changed")
            put("serviceConnected", serviceConnected)
            put("timestamp", timestamp)
        }.toString()
        mainHandler.post { runCatching { activeSink.success(payload) } }
    }
}
