package com.noe.app.storage

import android.content.ContentValues
import android.database.Cursor
import org.json.JSONObject

/**
 * Native staging entity matching `SCHEMA.md §4.2` (`noe_staging.db`).
 */
data class StagingNotificationEntity(
    val id: Long = 0L,
    val sbnKey: String,
    val packageName: String,
    val titleMasked: String,
    val bodyMasked: String,
    val postedAt: Long,
    val fingerprintHash: String,
    val parseStatus: String,
    val parsedType: String? = null,
    val parsedAmountIdr: Long? = null,
    val parsedCurrency: String? = "IDR",
    val parsedOriginalMinor: Long? = null,
    val parsedMerchant: String? = null,
    val matchedAccountId: String? = null,
    val errorReason: String? = null,
    val createdAt: Long,
    val drainedAt: Long? = null,
    val resolvedAt: Long? = null,
) {
    fun toContentValues(): ContentValues = ContentValues().apply {
        put("sbn_key", sbnKey)
        put("package_name", packageName)
        put("title_masked", titleMasked)
        put("body_masked", bodyMasked)
        put("posted_at", postedAt)
        put("fingerprint_hash", fingerprintHash)
        put("parse_status", parseStatus)
        put("parsed_type", parsedType)
        if (parsedAmountIdr != null) put("parsed_amount_idr", parsedAmountIdr)
        put("parsed_currency", parsedCurrency ?: "IDR")
        if (parsedOriginalMinor != null) put("parsed_original_minor", parsedOriginalMinor)
        put("parsed_merchant", parsedMerchant)
        put("matched_account_id", matchedAccountId)
        put("error_reason", errorReason)
        put("created_at", createdAt)
    }

    fun toJsonMap(appLabel: String = packageName): Map<String, Any?> = mapOf(
        "id" to id,
        "sbnKey" to sbnKey,
        "packageName" to packageName,
        "appLabel" to appLabel,
        "titleMasked" to titleMasked,
        "bodyMasked" to bodyMasked,
        "postedAt" to postedAt,
        "fingerprintHash" to fingerprintHash,
        "parseStatus" to parseStatus,
        "parsedType" to parsedType,
        "parsedAmountIdr" to parsedAmountIdr,
        "parsedCurrency" to (parsedCurrency ?: "IDR"),
        "parsedOriginalMinor" to parsedOriginalMinor,
        "parsedMerchant" to parsedMerchant,
        "matchedAccountId" to matchedAccountId,
        "errorReason" to errorReason,
        "createdAt" to createdAt,
        "drainedAt" to drainedAt,
        "resolvedAt" to resolvedAt,
    )

    companion object {
        const val STATUS_PARSED_READY = "parsed_ready"
        const val STATUS_PARSE_FAILED = "parse_failed"
        const val STATUS_DRAINED = "drained"
        const val STATUS_RESOLVED_MANUAL = "resolved_manual"
        const val STATUS_DISMISSED = "dismissed"

        fun isTerminalPurgeable(status: String): Boolean =
            status == STATUS_DRAINED ||
                status == STATUS_RESOLVED_MANUAL ||
                status == STATUS_DISMISSED

        fun cutoffEpochMs(nowMs: Long, purgeDays: Int): Long =
            nowMs - (purgeDays.coerceAtLeast(1).toLong() * 24L * 60L * 60L * 1000L)

        fun shouldPurge(entity: StagingNotificationEntity, purgeDays: Int, nowMs: Long): Boolean {
            val cutoff = cutoffEpochMs(nowMs, purgeDays)
            return when (entity.parseStatus) {
                STATUS_DRAINED -> (entity.drainedAt ?: Long.MAX_VALUE) < cutoff
                STATUS_RESOLVED_MANUAL, STATUS_DISMISSED ->
                    (entity.resolvedAt ?: Long.MAX_VALUE) < cutoff
                else -> false
            }
        }

        fun fromCursor(c: Cursor): StagingNotificationEntity = StagingNotificationEntity(
            id = c.getLong(c.getColumnIndexOrThrow("id")),
            sbnKey = c.getString(c.getColumnIndexOrThrow("sbn_key")),
            packageName = c.getString(c.getColumnIndexOrThrow("package_name")),
            titleMasked = c.getString(c.getColumnIndexOrThrow("title_masked")),
            bodyMasked = c.getString(c.getColumnIndexOrThrow("body_masked")),
            postedAt = c.getLong(c.getColumnIndexOrThrow("posted_at")),
            fingerprintHash = c.getString(c.getColumnIndexOrThrow("fingerprint_hash")),
            parseStatus = c.getString(c.getColumnIndexOrThrow("parse_status")),
            parsedType = c.stringOrNull("parsed_type"),
            parsedAmountIdr = c.longOrNull("parsed_amount_idr"),
            parsedCurrency = c.stringOrNull("parsed_currency"),
            parsedOriginalMinor = c.longOrNull("parsed_original_minor"),
            parsedMerchant = c.stringOrNull("parsed_merchant"),
            matchedAccountId = c.stringOrNull("matched_account_id"),
            errorReason = c.stringOrNull("error_reason"),
            createdAt = c.getLong(c.getColumnIndexOrThrow("created_at")),
            drainedAt = c.longOrNull("drained_at"),
            resolvedAt = c.longOrNull("resolved_at"),
        )

        private fun Cursor.stringOrNull(col: String): String? {
            val idx = getColumnIndexOrThrow(col)
            return if (isNull(idx)) null else getString(idx)
        }

        private fun Cursor.longOrNull(col: String): Long? {
            val idx = getColumnIndexOrThrow(col)
            return if (isNull(idx)) null else getLong(idx)
        }
    }
}
