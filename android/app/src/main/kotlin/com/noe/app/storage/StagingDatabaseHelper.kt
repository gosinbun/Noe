package com.noe.app.storage

import android.content.ContentValues
import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper

/**
 * Single owner of `noe_staging.db` (Kotlin background exclusive, `RULES.md §1.5`).
 * Enforces 5-status lifecycle and 7-day auto-purge that NEVER removes `parse_failed`.
 */
class StagingDatabaseHelper(context: Context) :
    SQLiteOpenHelper(context.applicationContext, DB_NAME, null, DB_VERSION) {

    override fun onConfigure(db: SQLiteDatabase) {
        super.onConfigure(db)
        db.enableWriteAheadLogging()
        db.execSQL("PRAGMA foreign_keys = ON;")
        db.execSQL("PRAGMA busy_timeout = 3000;")
    }

    override fun onCreate(db: SQLiteDatabase) {
        db.execSQL(
            """
            CREATE TABLE notification_staging (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              sbn_key TEXT NOT NULL,
              package_name TEXT NOT NULL,
              title_masked TEXT NOT NULL DEFAULT '',
              body_masked TEXT NOT NULL,
              posted_at INTEGER NOT NULL,
              fingerprint_hash TEXT NOT NULL UNIQUE,
              parse_status TEXT NOT NULL CHECK (
                parse_status IN ('parsed_ready','parse_failed','drained','resolved_manual','dismissed')
              ),
              parsed_type TEXT NULL CHECK (
                parsed_type IS NULL OR parsed_type IN ('expense','transfer','income')
              ),
              parsed_amount_idr INTEGER NULL CHECK (parsed_amount_idr IS NULL OR parsed_amount_idr > 0),
              parsed_currency TEXT NULL DEFAULT 'IDR',
              parsed_original_minor INTEGER NULL CHECK (parsed_original_minor IS NULL OR parsed_original_minor > 0),
              parsed_merchant TEXT NULL,
              matched_account_id TEXT NULL,
              error_reason TEXT NULL,
              created_at INTEGER NOT NULL,
              drained_at INTEGER NULL,
              resolved_at INTEGER NULL
            )
            """.trimIndent(),
        )
        db.execSQL("CREATE INDEX idx_staging_status_posted ON notification_staging (parse_status, posted_at ASC)")
        db.execSQL("CREATE INDEX idx_staging_purge ON notification_staging (parse_status, drained_at, resolved_at)")
    }

    override fun onUpgrade(db: SQLiteDatabase, oldVersion: Int, newVersion: Int) = Unit

    @Synchronized
    fun insertIfNew(entity: StagingNotificationEntity): Long = writableDatabase.insertWithOnConflict(
        TABLE,
        null,
        entity.toContentValues(),
        SQLiteDatabase.CONFLICT_IGNORE,
    )

    @Synchronized
    fun queryByStatus(status: String, limit: Int, ascending: Boolean): List<StagingNotificationEntity> {
        val safeLimit = limit.coerceIn(1, 500)
        val order = if (ascending) "posted_at ASC" else "posted_at DESC"
        val items = mutableListOf<StagingNotificationEntity>()
        readableDatabase.query(
            TABLE,
            null,
            "parse_status = ?",
            arrayOf(status),
            null,
            null,
            order,
            safeLimit.toString(),
        ).use { cursor ->
            while (cursor.moveToNext()) items.add(StagingNotificationEntity.fromCursor(cursor))
        }
        return items
    }

    @Synchronized
    fun markDrainedAndPurge(
        ids: List<Long>,
        purgeDays: Int,
        nowMs: Long = System.currentTimeMillis(),
    ): Pair<Int, Int> {
        val db = writableDatabase
        var updated = 0
        db.beginTransaction()
        try {
            val cv = ContentValues().apply {
                put("parse_status", StagingNotificationEntity.STATUS_DRAINED)
                put("drained_at", nowMs)
            }
            for (id in ids) {
                updated += db.update(
                    TABLE,
                    cv,
                    "id = ? AND parse_status = ?",
                    arrayOf(id.toString(), StagingNotificationEntity.STATUS_PARSED_READY),
                )
            }
            val purged = purgeOldTerminalLocked(db, purgeDays, nowMs)
            db.setTransactionSuccessful()
            return Pair(updated, purged)
        } finally {
            db.endTransaction()
        }
    }

    @Synchronized
    fun markFailedTerminalAndPurge(
        stagingId: Long,
        targetStatus: String,
        purgeDays: Int,
        nowMs: Long = System.currentTimeMillis(),
    ): Pair<Boolean, Int> {
        val db = writableDatabase
        db.beginTransaction()
        try {
            val cv = ContentValues().apply {
                put("parse_status", targetStatus)
                put("resolved_at", nowMs)
            }
            val rows = db.update(
                TABLE,
                cv,
                "id = ? AND parse_status = ?",
                arrayOf(stagingId.toString(), StagingNotificationEntity.STATUS_PARSE_FAILED),
            )
            val purged = purgeOldTerminalLocked(db, purgeDays, nowMs)
            db.setTransactionSuccessful()
            return Pair(rows > 0, purged)
        } finally {
            db.endTransaction()
        }
    }

    @Synchronized
    fun countReadyAndFailedSince(sinceEpochMs: Long): Int {
        readableDatabase.rawQuery(
            "SELECT COUNT(*) FROM $TABLE WHERE posted_at >= ? AND parse_status IN (?, ?)",
            arrayOf(
                sinceEpochMs.toString(),
                StagingNotificationEntity.STATUS_PARSED_READY,
                StagingNotificationEntity.STATUS_DRAINED,
            ),
        ).use { c -> return if (c.moveToFirst()) c.getInt(0) else 0 }
    }

    private fun purgeOldTerminalLocked(db: SQLiteDatabase, purgeDays: Int, nowMs: Long): Int {
        val cutoff = StagingNotificationEntity.cutoffEpochMs(nowMs, purgeDays).toString()
        return db.delete(
            TABLE,
            "(parse_status = ? AND drained_at IS NOT NULL AND drained_at < ?) " +
                "OR (parse_status IN (?, ?) AND resolved_at IS NOT NULL AND resolved_at < ?)",
            arrayOf(
                StagingNotificationEntity.STATUS_DRAINED,
                cutoff,
                StagingNotificationEntity.STATUS_RESOLVED_MANUAL,
                StagingNotificationEntity.STATUS_DISMISSED,
                cutoff,
            ),
        )
    }

    companion object {
        private const val DB_NAME = "noe_staging.db"
        private const val DB_VERSION = 1
        private const val TABLE = "notification_staging"
    }
}
