package com.noe.app.listener

import android.content.ComponentName
import android.content.Context
import android.os.PowerManager
import android.provider.Settings
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.Worker
import androidx.work.WorkerParameters
import java.util.concurrent.TimeUnit

/**
 * Periodic WorkManager job verifying NotificationListenerService health (`ARCHITECTURE.md §2`).
 */
class ListenerHealthWorker(
    appContext: Context,
    params: WorkerParameters,
) : Worker(appContext, params) {

    override fun doWork(): Result {
        val granted = isNotificationListenerEnabled(applicationContext)
        val connected = NoeNotificationListenerService.isConnected
        if (!granted || !connected) {
            LocalAlertNotifier.notifyListenerDisconnected(applicationContext)
        }
        return Result.success()
    }

    companion object {
        private const val WORK_NAME = "noe_listener_health_check"

        fun schedule(context: Context) {
            val req = PeriodicWorkRequestBuilder<ListenerHealthWorker>(6, TimeUnit.HOURS).build()
            WorkManager.getInstance(context.applicationContext).enqueueUniquePeriodicWork(
                WORK_NAME,
                ExistingPeriodicWorkPolicy.KEEP,
                req,
            )
        }

        fun isNotificationListenerEnabled(context: Context): Boolean {
            val flat = Settings.Secure.getString(
                context.contentResolver,
                "enabled_notification_listeners",
            ).orEmpty()
            val expected = ComponentName(
                context.applicationContext,
                NoeNotificationListenerService::class.java,
            ).flattenToString()
            return flat.split(':').any { it.equals(expected, ignoreCase = true) }
        }

        fun isBatteryUnrestricted(context: Context): Boolean {
            val pm = context.getSystemService(Context.POWER_SERVICE) as? PowerManager ?: return false
            return pm.isIgnoringBatteryOptimizations(context.packageName)
        }
    }
}
