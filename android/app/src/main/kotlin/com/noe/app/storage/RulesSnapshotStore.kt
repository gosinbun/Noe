package com.noe.app.storage

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject
import java.io.File

data class SnapshotRule(
    val ruleId: String,
    val direction: String,
    val priority: Int,
    val targetAccountId: String?,
    val matchTitlePattern: String?,
    val matchBodyPattern: String,
    val amountRegex: String?,
    val currencyRegex: String?,
    val merchantRegex: String?,
    val pocketRegex: String?,
)

data class SnapshotSubAccount(
    val accountId: String,
    val subAccountAliases: List<String>,
    val ownerAliases: List<String>,
)

data class SnapshotSource(
    val sourceId: String,
    val packageName: String,
    val appLabel: String,
    val defaultAccountId: String,
    val defaultAccountOwnerAliases: List<String>,
    val subAccounts: List<SnapshotSubAccount>,
    val rules: List<SnapshotRule>,
)

data class RulesSnapshot(
    val version: Int,
    val generatedAt: Long,
    val largeAmountThresholdIdr: Long,
    val globalOwnerAliases: List<String>,
    val enabledSources: List<SnapshotSource>,
) {
    fun findSourceByPackage(packageName: String): SnapshotSource? =
        enabledSources.firstOrNull { it.packageName == packageName }

    fun appLabelForPackage(packageName: String): String =
        findSourceByPackage(packageName)?.appLabel ?: packageName

    companion object {
        fun parse(rawJson: String): RulesSnapshot {
            val root = JSONObject(rawJson)
            val sourcesArr = root.optJSONArray("enabled_sources") ?: JSONArray()
            val sources = buildList {
                for (i in 0 until sourcesArr.length()) {
                    val obj = sourcesArr.optJSONObject(i) ?: continue
                    add(parseSource(obj))
                }
            }
            return RulesSnapshot(
                version = root.optInt("version", 1),
                generatedAt = root.optLong("generated_at", 0L),
                largeAmountThresholdIdr = root.optLong("large_amount_threshold_idr", 500000L),
                globalOwnerAliases = parseStrings(root.optJSONArray("global_owner_aliases")),
                enabledSources = sources,
            )
        }

        private fun parseSource(obj: JSONObject): SnapshotSource {
            val subArr = obj.optJSONArray("sub_accounts") ?: JSONArray()
            val subs = buildList {
                for (i in 0 until subArr.length()) {
                    val s = subArr.optJSONObject(i) ?: continue
                    add(
                        SnapshotSubAccount(
                            accountId = s.optString("account_id", ""),
                            subAccountAliases = parseStrings(s.optJSONArray("sub_account_aliases")),
                            ownerAliases = parseStrings(s.optJSONArray("owner_aliases")),
                        ),
                    )
                }
            }
            val rulesArr = obj.optJSONArray("rules") ?: JSONArray()
            val rules = buildList {
                for (i in 0 until rulesArr.length()) {
                    val r = rulesArr.optJSONObject(i) ?: continue
                    add(
                        SnapshotRule(
                            ruleId = r.optString("rule_id", ""),
                            direction = r.optString("direction", "expense"),
                            priority = r.optInt("priority", 10),
                            targetAccountId = r.optStringOrNull("target_account_id"),
                            matchTitlePattern = r.optStringOrNull("match_title_pattern"),
                            matchBodyPattern = r.optString("match_body_pattern", ""),
                            amountRegex = r.optStringOrNull("amount_regex"),
                            currencyRegex = r.optStringOrNull("currency_regex"),
                            merchantRegex = r.optStringOrNull("merchant_regex"),
                            pocketRegex = r.optStringOrNull("pocket_regex"),
                        ),
                    )
                }
            }.sortedBy { it.priority }

            return SnapshotSource(
                sourceId = obj.optString("source_id", ""),
                packageName = obj.optString("package_name", ""),
                appLabel = obj.optString("app_label", ""),
                defaultAccountId = obj.optString("default_account_id", ""),
                defaultAccountOwnerAliases = parseStrings(
                    obj.optJSONArray("default_account_owner_aliases"),
                ),
                subAccounts = subs,
                rules = rules,
            )
        }

        private fun parseStrings(arr: JSONArray?): List<String> {
            if (arr == null) return emptyList()
            return buildList {
                for (i in 0 until arr.length()) {
                    val v = arr.optString(i, "").trim()
                    if (v.isNotEmpty()) add(v)
                }
            }
        }

        private fun JSONObject.optStringOrNull(key: String): String? {
            if (isNull(key)) return null
            val v = optString(key, "").trim()
            return v.ifEmpty { null }
        }
    }
}

/**
 * Atomic `.tmp -> rename` store for `rules_snapshot.json` inside app-private `filesDir`.
 */
class RulesSnapshotStore(context: Context) {
    private val snapshotFile = File(context.applicationContext.filesDir, FILE_NAME)
    private val tempFile = File(context.applicationContext.filesDir, "$FILE_NAME.tmp")

    @Volatile
    private var cached: RulesSnapshot? = null

    @Synchronized
    fun writeAtomic(snapshotJson: String): Pair<Int, Int> {
        val parsed = RulesSnapshot.parse(snapshotJson)
        val bytes = snapshotJson.toByteArray(Charsets.UTF_8)
        tempFile.writeBytes(bytes)
        if (!tempFile.renameTo(snapshotFile)) {
            snapshotFile.writeBytes(bytes)
            tempFile.delete()
        }
        cached = parsed
        return Pair(parsed.version, bytes.size)
    }

    @Synchronized
    fun read(): RulesSnapshot? {
        cached?.let { return it }
        if (!snapshotFile.exists()) return null
        return runCatching {
            val parsed = RulesSnapshot.parse(snapshotFile.readText(Charsets.UTF_8))
            cached = parsed
            parsed
        }.getOrNull()
    }

    companion object {
        private const val FILE_NAME = "rules_snapshot.json"
    }
}
