package com.noe.app

import android.content.Intent
import android.os.Bundle
import android.view.WindowManager
import com.noe.app.bridge.NoeMethodChannelHandler
import com.noe.app.bridge.SafCsvExportHelper
import com.noe.app.bridge.StagingEventStream
import com.noe.app.listener.ListenerHealthWorker
import com.noe.app.listener.LocalAlertNotifier
import com.noe.app.listener.MidnightAiRecapWorker
import com.noe.app.storage.RulesSnapshotStore
import com.noe.app.storage.StagingDatabaseHelper
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/**
 * Main Flutter host Activity (`FlutterFragmentActivity` for Android BiometricPrompt),
 * enforces `FLAG_SECURE`, registers native channels, and captures notification intents.
 */
class MainActivity : FlutterFragmentActivity() {
    private lateinit var safHelper: SafCsvExportHelper
    private var pendingAction: String? = null
    private var pendingStagingId: Long? = null
    private var pendingNotificationHash: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        safHelper = SafCsvExportHelper(this)
        captureLaunchIntent(intent)
        LocalAlertNotifier.ensureChannels(applicationContext)
        ListenerHealthWorker.schedule(applicationContext)
        MidnightAiRecapWorker.schedule(applicationContext)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        captureLaunchIntent(intent)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val stagingDb = StagingDatabaseHelper(applicationContext)
        val snapshotStore = RulesSnapshotStore(applicationContext)
        val handler = NoeMethodChannelHandler(
            activity = this,
            stagingDb = stagingDb,
            snapshotStore = snapshotStore,
            safHelper = safHelper,
            consumePendingLaunchIntent = ::consumePendingLaunchIntent,
        )
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL)
            .setMethodCallHandler(handler)
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL)
            .setStreamHandler(StagingEventStream)
    }

    @Deprecated("Required for SAF ACTION_CREATE_DOCUMENT callback on FlutterFragmentActivity")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (::safHelper.isInitialized && safHelper.handleActivityResult(requestCode, resultCode, data)) {
            return
        }
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
    }

    private fun captureLaunchIntent(intent: Intent?) {
        val action = intent?.getStringExtra(LocalAlertNotifier.EXTRA_ACTION) ?: return
        pendingAction = action
        pendingStagingId = if (intent.hasExtra(LocalAlertNotifier.EXTRA_STAGING_ID)) {
            intent.getLongExtra(LocalAlertNotifier.EXTRA_STAGING_ID, -1L).takeIf { it > 0L }
        } else {
            null
        }
        pendingNotificationHash = intent.getStringExtra(LocalAlertNotifier.EXTRA_NOTIFICATION_HASH)
    }

    private fun consumePendingLaunchIntent(): Map<String, Any?> {
        val out = mapOf(
            "action" to pendingAction,
            "stagingId" to pendingStagingId,
            "notificationHash" to pendingNotificationHash,
        )
        pendingAction = null
        pendingStagingId = null
        pendingNotificationHash = null
        return out
    }

    companion object {
        private const val METHOD_CHANNEL = "com.noe.app/native_bridge"
        private const val EVENT_CHANNEL = "com.noe.app/staging_events"
    }
}
