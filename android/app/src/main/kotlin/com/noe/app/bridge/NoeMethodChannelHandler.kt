package com.noe.app.bridge

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.provider.Settings
import com.noe.app.listener.ListenerHealthWorker
import com.noe.app.listener.NoeNotificationListenerService
import com.noe.app.storage.RulesSnapshotStore
import com.noe.app.storage.StagingDatabaseHelper
import com.noe.app.storage.StagingNotificationEntity
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import org.json.JSONObject

/**
 * Implements all 10 standardized `MethodChannel("com.noe.app/native_bridge")` methods
 * (`ARCHITECTURE.md §5.1`) returning uniform `{ success, message, data, errors }` JSON envelopes.
 */
class NoeMethodChannelHandler(
    private val activity: Activity,
    private val stagingDb: StagingDatabaseHelper,
    private val snapshotStore: RulesSnapshotStore,
    private val safHelper: SafCsvExportHelper,
    private val consumePendingLaunchIntent: () -> Map<String, Any?>,
) : MethodChannel.MethodCallHandler {

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getPendingStaging" -> handleQueryStaging(call, result, StagingNotificationEntity.STATUS_PARSED_READY, ascending = true)
            "ackDrained" -> handleAckDrained(call, result)
            "getFailedStaging" -> handleQueryStaging(call, result, StagingNotificationEntity.STATUS_PARSE_FAILED, ascending = false)
            "resolveFailedStaging" -> handleTerminalFailed(call, result, StagingNotificationEntity.STATUS_RESOLVED_MANUAL)
            "dismissFailedStaging" -> handleTerminalFailed(call, result, StagingNotificationEntity.STATUS_DISMISSED)
            "syncRulesSnapshot" -> handleSyncSnapshot(call, result)
            "getListenerHealth" -> handleListenerHealth(result)
            "saveCsvWithSaf" -> handleSaveCsvSaf(call, result)
            "openSystemSettings" -> handleOpenSettings(call, result)
            "consumeLaunchIntent" -> handleConsumeIntent(result)
            else -> result.notImplemented()
        }
    }

    private fun handleQueryStaging(call: MethodCall, result: MethodChannel.Result, status: String, ascending: Boolean) {
        runCatching {
            val limit = call.argument<Int>("limit") ?: 100
            val snapshot = snapshotStore.read()
            val rows = stagingDb.queryByStatus(status, limit, ascending)
            val arr = JSONArray()
            for (row in rows) {
                val label = snapshot?.appLabelForPackage(row.packageName) ?: row.packageName
                arr.put(JSONObject(row.toJsonMap(label)))
            }
            val data = JSONObject().put("items", arr)
            result.success(okEnvelope("Staging items loaded.", data))
        }.onFailure {
            result.success(errEnvelope("STAGING_DB_READ_ERROR", "Failed to read staging queue."))
        }
    }

    private fun handleAckDrained(call: MethodCall, result: MethodChannel.Result) {
        runCatching {
            val rawIds = call.argument<List<Any>>("ids").orEmpty()
            val ids = rawIds.mapNotNull { (it as? Number)?.toLong() }
            val purgeDays = call.argument<Int>("purgeDays") ?: 7
            val (updated, purged) = stagingDb.markDrainedAndPurge(ids, purgeDays)
            val data = JSONObject().put("updatedCount", updated).put("purgedCount", purged)
            result.success(okEnvelope("Staging items acknowledged.", data))
        }.onFailure {
            result.success(errEnvelope("STAGING_DB_WRITE_ERROR", "Failed to acknowledge drained staging rows."))
        }
    }

    private fun handleTerminalFailed(call: MethodCall, result: MethodChannel.Result, targetStatus: String) {
        runCatching {
            val stagingId = (call.argument<Any>("stagingId") as? Number)?.toLong()
            if (stagingId == null) {
                result.success(errEnvelope("STAGING_NOT_FOUND", "Invalid stagingId."))
                return
            }
            val purgeDays = call.argument<Int>("purgeDays") ?: 7
            val (updated, purged) = stagingDb.markFailedTerminalAndPurge(stagingId, targetStatus, purgeDays)
            if (!updated) {
                result.success(errEnvelope("STAGING_NOT_FOUND", "Staging item not found."))
                return
            }
            val data = JSONObject().put("updated", true).put("purgedCount", purged)
            result.success(okEnvelope("Failed staging updated to $targetStatus.", data))
        }.onFailure {
            result.success(errEnvelope("STAGING_DB_WRITE_ERROR", "Failed to update failed staging item."))
        }
    }

    private fun handleSyncSnapshot(call: MethodCall, result: MethodChannel.Result) {
        runCatching {
            val raw = call.argument<String>("snapshotJson").orEmpty()
            val (version, bytes) = snapshotStore.writeAtomic(raw)
            val data = JSONObject().put("version", version).put("bytes", bytes)
            result.success(okEnvelope("Rules snapshot synced.", data))
        }.onFailure {
            result.success(errEnvelope("SNAPSHOT_IO_ERROR", "Failed to save rules_snapshot.json."))
        }
    }

    private fun handleListenerHealth(result: MethodChannel.Result) {
        runCatching {
            val granted = ListenerHealthWorker.isNotificationListenerEnabled(activity)
            val connected = NoeNotificationListenerService.isConnected
            val unrestricted = ListenerHealthWorker.isBatteryUnrestricted(activity)
            val data = JSONObject().apply {
                put("permissionGranted", granted)
                put("serviceConnected", connected)
                put("batteryUnrestricted", unrestricted)
                put("lastEventAt", NoeNotificationListenerService.lastEventAtMs ?: JSONObject.NULL)
            }
            result.success(okEnvelope("Listener health checked.", data))
        }.onFailure {
            result.success(errEnvelope("OS_CHECK_ERROR", "Unable to inspect Android listener health."))
        }
    }

    private fun handleSaveCsvSaf(call: MethodCall, result: MethodChannel.Result) {
        val fileName = call.argument<String>("fileName") ?: "noe_export.csv"
        val content = call.argument<String>("csvContent") ?: ""
        safHelper.launchCreateDocument(fileName, content, result)
    }

    private fun handleOpenSettings(call: MethodCall, result: MethodChannel.Result) {
        val target = call.argument<String>("target").orEmpty()
        runCatching {
            val intent = when (target) {
                "notification_listener" -> Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS)
                "battery" -> Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
                else -> Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                    data = Uri.parse("package:${activity.packageName}")
                }
            }.apply { addFlags(Intent.FLAG_ACTIVITY_NEW_TASK) }
            activity.startActivity(intent)
            result.success(okEnvelope("Opened Android settings ($target).", JSONObject().put("opened", true)))
        }.onFailure {
            result.success(errEnvelope("INTENT_NOT_FOUND", "Could not open Android system settings."))
        }
    }

    private fun handleConsumeIntent(result: MethodChannel.Result) {
        runCatching {
            val data = JSONObject(consumePendingLaunchIntent())
            result.success(okEnvelope("Launch intent consumed.", data))
        }.onFailure {
            result.success(errEnvelope("INTENT_READ_ERROR", "Could not read launch intent."))
        }
    }

    private fun okEnvelope(message: String, data: JSONObject): String = JSONObject().apply {
        put("success", true)
        put("message", message)
        put("data", data)
        put("errors", JSONObject.NULL)
    }.toString()

    private fun errEnvelope(code: String, message: String): String {
        val err = JSONObject().apply {
            put("code", code)
            put("field", JSONObject.NULL)
            put("detail", message)
        }
        return JSONObject().apply {
            put("success", false)
            put("message", message)
            put("data", JSONObject.NULL)
            put("errors", JSONArray().put(err))
        }.toString()
    }
}
