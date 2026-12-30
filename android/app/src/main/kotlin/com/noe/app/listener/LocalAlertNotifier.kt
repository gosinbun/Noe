package com.noe.app.listener

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import com.noe.app.MainActivity
import com.noe.app.R

/**
 * Posts Android local notifications with deep-link PendingIntent extras
 * (`open_failed_parse`, `open_large_confirm`, `open_listener_settings`, `open_analytics_recap`).
 */
object LocalAlertNotifier {
    private const val CHANNEL_ALERTS = "noe_tx_alerts"
    private const val CHANNEL_SYSTEM = "noe_system_health"

    const val EXTRA_ACTION = "noe_launch_action"
    const val EXTRA_STAGING_ID = "noe_launch_staging_id"
    const val EXTRA_NOTIFICATION_HASH = "noe_launch_notification_hash"

    fun ensureChannels(context: Context) {
        val mgr = context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager ?: return
        val txChannel = NotificationChannel(
            CHANNEL_ALERTS,
            "Transaction & Review Alerts",
            NotificationManager.IMPORTANCE_HIGH,
        ).apply {
            description = "Alerts for large expenses, offline FX, and parse failures."
        }
        val sysChannel = NotificationChannel(
            CHANNEL_SYSTEM,
            "Listener Health & Daily Recap",
            NotificationManager.IMPORTANCE_DEFAULT,
        ).apply {
            description = "Background listener health checks and midnight 00:00 AI recap alerts."
        }
        mgr.createNotificationChannel(txChannel)
        mgr.createNotificationChannel(sysChannel)
    }

    fun notifyFailedParse(context: Context, stagingId: Long, appLabel: String) {
        post(
            context = context,
            channelId = CHANNEL_ALERTS,
            notifId = (2000 + (stagingId % 900)).toInt(),
            title = "Failed to capture $appLabel transaction",
            body = "Tap to review masked notification and record manually.",
            action = "open_failed_parse",
            stagingId = stagingId,
        )
    }

    fun notifyLargeOrFxConfirm(
        context: Context,
        notificationHash: String,
        merchant: String,
        isFx: Boolean,
    ) {
        val title = if (isFx) "Foreign currency needs IDR confirmation" else "Large expense needs confirmation"
        val body = if (isFx) {
            "Confirm final IDR amount for $merchant."
        } else {
            "Tap to confirm or convert $merchant to a transfer."
        }
        post(
            context = context,
            channelId = CHANNEL_ALERTS,
            notifId = 3000 + (notificationHash.hashCode() and 0x3FF),
            title = title,
            body = body,
            action = "open_large_confirm",
            notificationHash = notificationHash,
        )
    }

    fun notifyListenerDisconnected(context: Context) {
        post(
            context = context,
            channelId = CHANNEL_SYSTEM,
            notifId = 4001,
            title = "Noe notification listener disconnected",
            body = "Tap to check Notification Access or Battery Saver settings.",
            action = "open_listener_settings",
        )
    }

    fun notifyMidnightRecapReady(context: Context, txCount: Int) {
        post(
            context = context,
            channelId = CHANNEL_SYSTEM,
            notifId = 4002,
            title = "Daily AI Recap ready",
            body = "$txCount notification transaction(s) recorded today. Open Analytics to view recap.",
            action = "open_analytics_recap",
        )
    }

    private fun post(
        context: Context,
        channelId: String,
        notifId: Int,
        title: String,
        body: String,
        action: String,
        stagingId: Long? = null,
        notificationHash: String? = null,
    ) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val granted = ContextCompat.checkSelfPermission(
                context,
                Manifest.permission.POST_NOTIFICATIONS,
            ) == PackageManager.PERMISSION_GRANTED
            if (!granted) return
        }
        ensureChannels(context)
        val intent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra(EXTRA_ACTION, action)
            if (stagingId != null) putExtra(EXTRA_STAGING_ID, stagingId)
            if (notificationHash != null) putExtra(EXTRA_NOTIFICATION_HASH, notificationHash)
        }
        val pi = PendingIntent.getActivity(
            context,
            notifId,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val notification = NotificationCompat.Builder(context, channelId)
            .setSmallIcon(R.drawable.ic_stat_noe)
            .setContentTitle(title)
            .setContentText(body)
            .setAutoCancel(true)
            .setContentIntent(pi)
            .build()
        runCatching { NotificationManagerCompat.from(context).notify(notifId, notification) }
    }
}
