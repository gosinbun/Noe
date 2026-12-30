package com.noe.app.listener

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Re-schedules periodic WorkManager health & midnight AI recap jobs after device reboot.
 */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context?, intent: Intent?) {
        val ctx = context ?: return
        val action = intent?.action ?: return
        if (action == Intent.ACTION_BOOT_COMPLETED || action == Intent.ACTION_MY_PACKAGE_REPLACED) {
            ListenerHealthWorker.schedule(ctx)
            MidnightAiRecapWorker.schedule(ctx)
        }
    }
}
