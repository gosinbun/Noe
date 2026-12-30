package com.noe.app

import com.noe.app.listener.NotificationParserEngine
import com.noe.app.listener.ParseEvaluation
import com.noe.app.listener.SensitiveDataMasker
import com.noe.app.storage.RulesSnapshot
import com.noe.app.storage.StagingNotificationEntity
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class NotificationParserEngineTest {
    private val sampleSnapshot = RulesSnapshot.parse(
        """
        {
          "version": 1,
          "generated_at": 1797932400000,
          "large_amount_threshold_idr": 500000,
          "global_owner_aliases": ["Jimmy", "Own Account"],
          "enabled_sources": [
            {
              "source_id": "src_jago",
              "package_name": "com.jago.digitalBanking",
              "app_label": "Bank Jago",
              "default_account_id": "acc_jago_main",
              "default_account_owner_aliases": ["Jimmy"],
              "sub_accounts": [
                {
                  "account_id": "acc_jago_food",
                  "sub_account_aliases": ["Kantong Makan", "Food Pocket", "Makan"],
                  "owner_aliases": ["Jimmy"]
                }
              ],
              "rules": [
                {
                  "rule_id": "rule_jago_exp",
                  "direction": "expense",
                  "priority": 10,
                  "target_account_id": null,
                  "match_title_pattern": null,
                  "match_body_pattern": "(qris|bayar|transaksi|debit|payment)",
                  "amount_regex": "rp\\.?\\s?([\\d.,]+)",
                  "currency_regex": "(USD|SGD|EUR|GBP|JPY|AUD|MYR)\\s?([\\d.,]+)",
                  "merchant_regex": "(?:di|at)\\s+([^\\n.,]+)",
                  "pocket_regex": "(?:kantong|pocket)\\s+([a-z0-9 ]+)"
                }
              ]
            },
            {
              "source_id": "src_shopee",
              "package_name": "com.shopee.id",
              "app_label": "Shopee",
              "default_account_id": "acc_spay",
              "default_account_owner_aliases": [],
              "sub_accounts": [],
              "rules": [
                {
                  "rule_id": "rule_shopee_promo",
                  "direction": "ignore_promo",
                  "priority": 1,
                  "target_account_id": null,
                  "match_title_pattern": null,
                  "match_body_pattern": "(flash sale|voucher|cashback|paket.*dikirim|diskon)",
                  "amount_regex": null,
                  "currency_regex": null,
                  "merchant_regex": null,
                  "pocket_regex": null
                },
                {
                  "rule_id": "rule_shopee_pay",
                  "direction": "expense",
                  "priority": 10,
                  "target_account_id": "acc_spay",
                  "match_title_pattern": null,
                  "match_body_pattern": "(pembayaran|berhasil|bayar)",
                  "amount_regex": "rp\\.?\\s?([\\d.,]+)",
                  "currency_regex": null,
                  "merchant_regex": "(?:di|at)\\s+([^\\n.,]+)",
                  "pocket_regex": null
                }
              ]
            }
          ]
        }
        """.trimIndent(),
    )

    @Test
    fun extractsJagoQrisWithPocketAndFallsBackToMainPocket() {
        val withPocket = NotificationParserEngine.evaluate(
            snapshot = sampleSnapshot,
            packageName = "com.jago.digitalBanking",
            title = "Pembayaran QRIS Berhasil",
            body = "Bayar QRIS Rp 42.000 di Kopi Kenangan pakai Kantong Makan",
        )
        assertTrue(withPocket is ParseEvaluation.ParsedReady)
        val ok1 = withPocket as ParseEvaluation.ParsedReady
        assertEquals("expense", ok1.type)
        assertEquals(42000L, ok1.amountIdr)
        assertEquals("IDR", ok1.currency)
        assertEquals("acc_jago_food", ok1.matchedAccountId)
        assertFalse(ok1.triggersLargeOrFxAlert)

        val fallback = NotificationParserEngine.evaluate(
            snapshot = sampleSnapshot,
            packageName = "com.jago.digitalBanking",
            title = "Pembayaran QRIS Berhasil",
            body = "Bayar QRIS Rp 650.000 di Toko Elektronik",
        )
        assertTrue(fallback is ParseEvaluation.ParsedReady)
        val ok2 = fallback as ParseEvaluation.ParsedReady
        assertEquals("acc_jago_main", ok2.matchedAccountId)
        assertEquals(650000L, ok2.amountIdr)
        assertTrue(ok2.triggersLargeOrFxAlert)
    }

    @Test
    fun dropsShopeePromoAndNonAllowlistInRam() {
        val promo = NotificationParserEngine.evaluate(
            snapshot = sampleSnapshot,
            packageName = "com.shopee.id",
            title = "Flash Sale 12.12!",
            body = "Diskon Voucher Rp 50.000 dan paket sedang dikirim hari ini",
        )
        assertEquals(ParseEvaluation.DropInRam, promo)

        val nonAllowlist = NotificationParserEngine.evaluate(
            snapshot = sampleSnapshot,
            packageName = "com.whatsapp",
            title = "Friend",
            body = "Bayar Rp 50.000 ya",
        )
        assertEquals(ParseEvaluation.DropInRam, nonAllowlist)
    }

    @Test
    fun masksOtpCardAndAccountNumbersAndDropsPureOtp() {
        val masked = SensitiveDataMasker.mask(
            "Kode OTP: 849201 untuk kartu 4111-2222-3333-4444 rek 1234567890",
        )
        assertFalse(masked.contains("849201"))
        assertFalse(masked.contains("4111-2222"))
        assertFalse(masked.contains("1234567890"))
        assertTrue(masked.contains("4444"))
        assertTrue(masked.contains("7890"))

        val otpEval = NotificationParserEngine.evaluate(
            snapshot = sampleSnapshot,
            packageName = "com.jago.digitalBanking",
            title = "Kode OTP",
            body = "Jangan berikan kode verifikasi 123456 kepada siapa pun",
        )
        assertEquals(ParseEvaluation.DropInRam, otpEval)
    }

    @Test
    fun extractsOfflineForeignCurrencyAndDetectsParseFailed() {
        val fx = NotificationParserEngine.evaluate(
            snapshot = sampleSnapshot,
            packageName = "com.jago.digitalBanking",
            title = "Card Payment",
            body = "Debit payment USD 9.99 at Spotify Premium",
        )
        assertTrue(fx is ParseEvaluation.ParsedReady)
        val fxReady = fx as ParseEvaluation.ParsedReady
        assertEquals("USD", fxReady.currency)
        assertEquals(999L, fxReady.originalMinor)
        assertNull(fxReady.amountIdr)
        assertTrue(fxReady.triggersLargeOrFxAlert)

        val failed = NotificationParserEngine.evaluate(
            snapshot = sampleSnapshot,
            packageName = "com.jago.digitalBanking",
            title = "Transaksi Berhasil",
            body = "Pembayaran QRIS berhasil diproses tanpa nominal terbaca",
        )
        assertTrue(failed is ParseEvaluation.ParseFailed)
    }

    @Test
    fun stagingPurgePreservesParseFailedAndPurgesOldTerminalRows() {
        val now = 1_800_000_000_000L
        val tenDaysAgo = now - (10L * 24L * 60L * 60L * 1000L)
        val twoDaysAgo = now - (2L * 24L * 60L * 60L * 1000L)

        val oldDrained = StagingNotificationEntity(
            id = 1, sbnKey = "k1", packageName = "com.jago.digitalBanking",
            titleMasked = "T", bodyMasked = "B", postedAt = tenDaysAgo,
            fingerprintHash = "h1", parseStatus = StagingNotificationEntity.STATUS_DRAINED,
            createdAt = tenDaysAgo, drainedAt = tenDaysAgo,
        )
        val recentResolved = oldDrained.copy(
            id = 2, fingerprintHash = "h2",
            parseStatus = StagingNotificationEntity.STATUS_RESOLVED_MANUAL,
            drainedAt = null, resolvedAt = twoDaysAgo,
        )
        val oldDismissed = oldDrained.copy(
            id = 3, fingerprintHash = "h3",
            parseStatus = StagingNotificationEntity.STATUS_DISMISSED,
            drainedAt = null, resolvedAt = tenDaysAgo,
        )
        val oldFailed = oldDrained.copy(
            id = 4, fingerprintHash = "h4",
            parseStatus = StagingNotificationEntity.STATUS_PARSE_FAILED,
            drainedAt = null, resolvedAt = null,
        )

        assertTrue(StagingNotificationEntity.shouldPurge(oldDrained, 7, now))
        assertFalse(StagingNotificationEntity.shouldPurge(recentResolved, 7, now))
        assertTrue(StagingNotificationEntity.shouldPurge(oldDismissed, 7, now))
        assertFalse(StagingNotificationEntity.shouldPurge(oldFailed, 7, now))
    }
}
