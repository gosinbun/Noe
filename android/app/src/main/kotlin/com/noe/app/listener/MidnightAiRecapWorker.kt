package com.noe.app.listener

import android.content.Context
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.Worker
import androidx.work.WorkerParameters
import com.noe.app.storage.StagingDatabaseHelper
import java.util.Calendar
import java.util.concurrent.TimeUnit

/**
 * Midnight `00:00` daily check: verifies if any transactions were captured in the past 24h
 * and notifies Owner to open Analytics Daily AI Recap (skips silently on 0-activity days).
 */
class MidnightAiRecapWorker(
    appContext: Context,
    params: WorkerParameters,
) : Worker(appContext, params) {

    override fun doWork(): Result {
        val db = StagingDatabaseHelper(applicationContext)
        val sinceMs = System.currentTimeMillis() - (24L * 60L * 60L * 1000L)
        val count = runCatching { db.countReadyAndFailedSince(sinceMs) }.getOrDefault(0)
        if (count > 0) {
            LocalAlertNotifier.notifyMidnightRecapReady(applicationContext, count)
        }
        return Result.success()
    }

    companion object {
        private const val WORK_NAME = "noe_midnight_ai_recap"

        fun schedule(context: Context) {
            val now = Calendar.getInstance()
            val nextMidnight = Calendar.getInstance().apply {
                add(Calendar.DAY_OF_YEAR, 1)
                set(Calendar.HOUR_OF_DAY, 0)
                set(Calendar.MINUTE, 1)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
            }
            val initialDelayMs = (nextMidnight.timeInMillis - now.timeInMillis).coerceAtLeast(60_000L)
            val req = PeriodicWorkRequestBuilder<MidnightAiRecapWorker>(24, TimeUnit.HOURS)
                .setInitialDelay(initialDelayMs, TimeUnit.MILLISECONDS)
                .build()
            WorkManager.getInstance(context.applicationContext).enqueueUniquePeriodicWork(
                WORK_NAME,
                ExistingPeriodicWorkPolicy.KEEP,
                req,
            )
        }
    }
}
