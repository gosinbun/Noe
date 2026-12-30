package com.noe.app.listener

import com.noe.app.storage.RulesSnapshot
import com.noe.app.storage.SnapshotRule
import com.noe.app.storage.SnapshotSource

sealed interface ParseEvaluation {
    data object DropInRam : ParseEvaluation

    data class ParsedReady(
        val type: String,
        val amountIdr: Long?,
        val currency: String,
        val originalMinor: Long?,
        val merchant: String,
        val matchedAccountId: String,
        val triggersLargeOrFxAlert: Boolean,
    ) : ParseEvaluation

    data class ParseFailed(
        val errorReason: String,
        val matchedAccountId: String,
    ) : ParseEvaluation
}

/**
 * Pure Kotlin notification parser engine (zero Android Context dependency, 100% JUnit 4 testable).
 */
object NotificationParserEngine {
    private val defaultRpRegex = Regex("""(?i)rp\.?\s?([\d.,]+)""")
    private val defaultFxRegex = Regex("""(?i)\b(USD|SGD|EUR|GBP|JPY|AUD|MYR)\s?([\d.,]+)""")
    private val txSignalKeyword = Regex(
        """(?i)\b(qris|bayar|pembayaran|transaksi|debit|kredit|transfer|uang\s*masuk|top[\s-]?up|payment|paid|charged|tagihan)\b""",
    )
    private val zeroDecimalCurrencies = setOf("JPY", "KRW", "VND", "IDR")

    fun evaluate(snapshot: RulesSnapshot, packageName: String, title: String, body: String): ParseEvaluation {
        val source = snapshot.findSourceByPackage(packageName) ?: return ParseEvaluation.DropInRam
        if (SensitiveDataMasker.isPureOtpNotification(title, body)) return ParseEvaluation.DropInRam
        val combined = "$title\n$body"

        for (rule in source.rules.sortedBy { it.priority }) {
            if (!matchesRule(rule, title, body)) continue
            if (rule.direction == "ignore_promo") return ParseEvaluation.DropInRam

            val matchedAcc = resolveAccountId(source, rule, combined)
            val fx = extractForeignCurrency(rule, combined)
            val idrAmount = extractIdrAmount(rule, combined)
            if (idrAmount == null && fx == null) {
                return ParseEvaluation.ParseFailed(
                    errorReason = "Matched '${rule.ruleId}' but could not extract amount",
                    matchedAccountId = matchedAcc,
                )
            }
            val finalType = resolveDirection(snapshot, source, rule.direction, combined)
            val merchant = extractMerchant(rule, combined, source.appLabel)
            val isFxPending = idrAmount == null && fx != null
            val currency = if (isFxPending) fx.first else "IDR"
            val isLargeExpense = !isFxPending && finalType == "expense" && (idrAmount ?: 0L) >= snapshot.largeAmountThresholdIdr

            return ParseEvaluation.ParsedReady(
                type = finalType,
                amountIdr = if (isFxPending) null else idrAmount,
                currency = currency,
                originalMinor = fx?.second,
                merchant = merchant,
                matchedAccountId = matchedAcc,
                triggersLargeOrFxAlert = isFxPending || isLargeExpense,
            )
        }

        val hasAmount = defaultRpRegex.containsMatchIn(combined) || defaultFxRegex.containsMatchIn(combined)
        if (hasAmount && txSignalKeyword.containsMatchIn(combined)) {
            return ParseEvaluation.ParseFailed(
                errorReason = "Transaction signal detected but no parser rule matched",
                matchedAccountId = source.defaultAccountId,
            )
        }
        return ParseEvaluation.DropInRam
    }

    private fun matchesRule(rule: SnapshotRule, title: String, body: String): Boolean {
        if (rule.matchBodyPattern.isBlank()) return false
        val bodyOk = runCatching { Regex(rule.matchBodyPattern, RegexOption.IGNORE_CASE).containsMatchIn(body) }.getOrDefault(false)
        if (!bodyOk) return false
        val titlePat = rule.matchTitlePattern
        return titlePat.isNullOrBlank() || runCatching { Regex(titlePat, RegexOption.IGNORE_CASE).containsMatchIn(title) }.getOrDefault(false)
    }

    private fun resolveAccountId(source: SnapshotSource, rule: SnapshotRule, text: String): String {
        val lower = text.lowercase()
        val pocketPat = rule.pocketRegex
        if (!pocketPat.isNullOrBlank()) {
            val candidate = runCatching { Regex(pocketPat, RegexOption.IGNORE_CASE).find(text)?.groupValues?.getOrNull(1) }
                .getOrNull()?.trim()?.lowercase()
            if (!candidate.isNullOrEmpty()) {
                source.subAccounts.firstOrNull { sub ->
                    sub.subAccountAliases.any { candidate.contains(it.lowercase()) || it.lowercase().contains(candidate) }
                }?.let { return it.accountId }
            }
        }
        source.subAccounts.firstOrNull { sub ->
            sub.subAccountAliases.any { it.isNotBlank() && lower.contains(it.lowercase()) }
        }?.let { return it.accountId }
        return rule.targetAccountId ?: source.defaultAccountId
    }

    private fun resolveDirection(snapshot: RulesSnapshot, source: SnapshotSource, ruleDirection: String, text: String): String {
        if (ruleDirection == "transfer") return "transfer"
        val lower = text.lowercase()
        val mentionsTransfer = lower.contains("transfer") || lower.contains("top up") || lower.contains("top-up") || lower.contains("topup")
        if (!mentionsTransfer) return ruleDirection
        val aliases = snapshot.globalOwnerAliases + source.defaultAccountOwnerAliases + source.subAccounts.flatMap { it.ownerAliases }
        return if (aliases.any { it.length >= 3 && lower.contains(it.lowercase()) }) "transfer" else ruleDirection
    }

    private fun extractIdrAmount(rule: SnapshotRule, text: String): Long? {
        val regex = rule.amountRegex?.takeIf { it.isNotBlank() }?.let { runCatching { Regex(it, RegexOption.IGNORE_CASE) }.getOrNull() } ?: defaultRpRegex
        val raw = regex.find(text)?.groupValues?.getOrNull(1) ?: return null
        return parseIdrNumber(raw)
    }

    private fun extractForeignCurrency(rule: SnapshotRule, text: String): Pair<String, Long>? {
        val regex = rule.currencyRegex?.takeIf { it.isNotBlank() }?.let { runCatching { Regex(it, RegexOption.IGNORE_CASE) }.getOrNull() } ?: defaultFxRegex
        val match = regex.find(text) ?: return null
        val code = match.groupValues.getOrNull(1)?.uppercase()?.trim() ?: return null
        if (code == "IDR") return null
        val rawAmount = match.groupValues.getOrNull(2)?.trim() ?: return null
        val minor = parseMinorUnits(code, rawAmount) ?: return null
        return Pair(code, minor)
    }

    private fun extractMerchant(rule: SnapshotRule, text: String, fallbackLabel: String): String {
        val pat = rule.merchantRegex?.takeIf { it.isNotBlank() }
        val found = if (pat != null) runCatching { Regex(pat, RegexOption.IGNORE_CASE).find(text)?.groupValues?.getOrNull(1) }.getOrNull()?.trim() else null
        return if (!found.isNullOrEmpty() && found.length >= 2) found.take(64) else "$fallbackLabel Transaction"
    }

    internal fun parseIdrNumber(raw: String): Long? {
        val t = raw.trim().trimEnd('.', ',')
        val norm = when {
            Regex("""^\d{1,3}(\.\d{3})+(,\d{1,2})?$""").matches(t) -> t.substringBefore(',').replace(".", "")
            Regex("""^\d{1,3}(,\d{3})+(\.\d{1,2})?$""").matches(t) -> t.substringBefore('.').replace(",", "")
            Regex("""^\d+[.,]\d{2}$""").matches(t) -> t.substringBefore('.').substringBefore(',')
            else -> t.replace(".", "").replace(",", "")
        }
        return norm.toLongOrNull()?.takeIf { it > 0L }
    }

    internal fun parseMinorUnits(currency: String, raw: String): Long? {
        val parts = raw.trim().replace(",", ".").split('.')
        val major = parts.getOrNull(0)?.filter { it.isDigit() }?.toLongOrNull() ?: return null
        if (currency in zeroDecimalCurrencies) return major.takeIf { it > 0L }
        val frac = (parts.getOrNull(1) ?: "00").filter { it.isDigit() }.padEnd(2, '0').take(2).toLongOrNull() ?: 0L
        return (major * 100L + frac).takeIf { it > 0L }
    }
}
