package com.noe.app.listener

import android.app.Notification
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import com.noe.app.bridge.StagingEventStream
import com.noe.app.storage.RulesSnapshotStore
import com.noe.app.storage.StagingDatabaseHelper
import com.noe.app.storage.StagingNotificationEntity
import java.util.concurrent.Executors

/**
 * Pure Kotlin background NotificationListenerService (`RULES.md §1.4–1.5`).
 * NEVER spawns or wakes FlutterEngine; drops non-allowlist & promo/OTP in RAM.
 */
class NoeNotificationListenerService : NotificationListenerService() {
    private val worker = Executors.newSingleThreadExecutor()
    private lateinit var stagingDb: StagingDatabaseHelper
    private lateinit var snapshotStore: RulesSnapshotStore

    override fun onCreate() {
        super.onCreate()
        stagingDb = StagingDatabaseHelper(applicationContext)
        snapshotStore = RulesSnapshotStore(applicationContext)
        LocalAlertNotifier.ensureChannels(applicationContext)
    }

    override fun onListenerConnected() {
        super.onListenerConnected()
        isConnected = true
        lastEventAtMs = System.currentTimeMillis()
        StagingEventStream.emitListenerHealthChanged(true)
    }

    override fun onListenerDisconnected() {
        super.onListenerDisconnected()
        isConnected = false
        StagingEventStream.emitListenerHealthChanged(false)
    }

    override fun onDestroy() {
        isConnected = false
        worker.shutdown()
        super.onDestroy()
    }

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        if (sbn == null) return
        val pkg = sbn.packageName ?: return
        if (pkg == applicationContext.packageName) return
        val notif = sbn.notification ?: return
        if ((notif.flags and Notification.FLAG_GROUP_SUMMARY) != 0) return

        val extras = notif.extras ?: return
        val title = extras.getCharSequence(Notification.EXTRA_TITLE)?.toString()?.trim().orEmpty()
        val bigText = extras.getCharSequence(Notification.EXTRA_BIG_TEXT)?.toString()?.trim()
        val text = extras.getCharSequence(Notification.EXTRA_TEXT)?.toString()?.trim()
        val body = if (!bigText.isNullOrBlank()) bigText else text.orEmpty()
        if (title.isBlank() && body.isBlank()) return

        val postedAt = sbn.postTime
        val sbnKey = sbn.key ?: "$pkg|$postedAt"
        lastEventAtMs = System.currentTimeMillis()

        worker.execute {
            runCatching { processInBackground(pkg, sbnKey, title, body, postedAt) }
        }
    }

    private fun processInBackground(
        pkg: String,
        sbnKey: String,
        title: String,
        body: String,
        postedAt: Long,
    ) {
        val snapshot = snapshotStore.read() ?: return
        val source = snapshot.findSourceByPackage(pkg) ?: return
        val eval = NotificationParserEngine.evaluate(snapshot, pkg, title, body)
        if (eval is ParseEvaluation.DropInRam) return

        val titleMasked = SensitiveDataMasker.mask(title)
        val bodyMasked = SensitiveDataMasker.mask(body)
        val minuteBucket = postedAt / 60000L
        val fingerprint = SensitiveDataMasker.sha256Hex(
            "$pkg|$titleMasked|$bodyMasked|$minuteBucket",
        )
        val nowMs = System.currentTimeMillis()

        val entity = when (eval) {
            is ParseEvaluation.ParsedReady -> StagingNotificationEntity(
                sbnKey = sbnKey,
                packageName = pkg,
                titleMasked = titleMasked,
                bodyMasked = bodyMasked,
                postedAt = postedAt,
                fingerprintHash = fingerprint,
                parseStatus = StagingNotificationEntity.STATUS_PARSED_READY,
                parsedType = eval.type,
                parsedAmountIdr = eval.amountIdr,
                parsedCurrency = eval.currency,
                parsedOriginalMinor = eval.originalMinor,
                parsedMerchant = eval.merchant,
                matchedAccountId = eval.matchedAccountId,
                createdAt = nowMs,
            )
            is ParseEvaluation.ParseFailed -> StagingNotificationEntity(
                sbnKey = sbnKey,
                packageName = pkg,
                titleMasked = titleMasked,
                bodyMasked = bodyMasked,
                postedAt = postedAt,
                fingerprintHash = fingerprint,
                parseStatus = StagingNotificationEntity.STATUS_PARSE_FAILED,
                matchedAccountId = eval.matchedAccountId,
                errorReason = eval.errorReason,
                createdAt = nowMs,
            )
            ParseEvaluation.DropInRam -> return
        }

        val insertedId = stagingDb.insertIfNew(entity)
        if (insertedId <= 0L) return

        StagingEventStream.emitStagingInserted(entity.parseStatus, insertedId, pkg, nowMs)
        when (eval) {
            is ParseEvaluation.ParseFailed ->
                LocalAlertNotifier.notifyFailedParse(applicationContext, insertedId, source.appLabel)
            is ParseEvaluation.ParsedReady ->
                if (eval.triggersLargeOrFxAlert) {
                    LocalAlertNotifier.notifyLargeOrFxConfirm(
                        applicationContext,
                        fingerprint,
                        eval.merchant,
                        eval.currency != "IDR",
                    )
                }
            ParseEvaluation.DropInRam -> Unit
        }
    }

    companion object {
        @Volatile
        var isConnected: Boolean = false
            private set

        @Volatile
        var lastEventAtMs: Long? = null
            private set
    }
}
