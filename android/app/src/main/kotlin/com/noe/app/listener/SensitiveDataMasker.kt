package com.noe.app.listener

import java.security.MessageDigest

/**
 * RAM-only sanitizer that masks OTP codes, card numbers, and account numbers
 * before any notification text is written to `noe_staging.db` (`RULES.md §5.3`).
 */
object SensitiveDataMasker {
    private val otpContextRegex = Regex(
        """(?i)\b(otp|kode\s*verifikasi|kode\s*akses|pin|passcode|verification\s*code)\b([^0-9]{0,16})(\d{4,8})\b""",
    )
    private val cardNumberRegex = Regex(
        """\b(?:\d{4}[-\s]?){3}\d{4}\b""",
    )
    private val accountNumberRegex = Regex(
        """(?i)\b(rek(?:ening)?|no\.?\s*rek|account|acct|kartu|card|va|virtual\s*account)\b([^0-9]{0,12})(\d{6,16})\b""",
    )
    private val longStandaloneDigitsRegex = Regex(
        """(?<!Rp)(?<!Rp\s)(?<!\d[.,])\b(\d{8,16})\b""",
    )

    fun isPureOtpNotification(title: String, body: String): Boolean {
        val text = "$title $body"
        val hasOtpWord = Regex("""(?i)\b(otp|kode\s*otp|kode\s*verifikasi|one[- ]time\s*password|jangan\s*berikan\s*kode)\b""")
            .containsMatchIn(text)
        val hasMoney = Regex("""(?i)\b(rp\.?\s*\d|idr\s*\d|usd\s*\d|sgd\s*\d|eur\s*\d)\b""")
            .containsMatchIn(text)
        return hasOtpWord && !hasMoney
    }

    fun mask(raw: String): String {
        if (raw.isBlank()) return ""
        var out = raw
        out = otpContextRegex.replace(out) { m ->
            "${m.groupValues[1]}${m.groupValues[2]}******"
        }
        out = cardNumberRegex.replace(out) { m ->
            val digits = m.value.filter { it.isDigit() }
            val tail = if (digits.length >= 4) digits.takeLast(4) else "****"
            "****-****-****-$tail"
        }
        out = accountNumberRegex.replace(out) { m ->
            val digits = m.groupValues[3]
            val tail = if (digits.length >= 4) digits.takeLast(4) else "****"
            "${m.groupValues[1]}${m.groupValues[2]}****$tail"
        }
        out = longStandaloneDigitsRegex.replace(out) { m ->
            val tail = m.groupValues[1].takeLast(4)
            "****$tail"
        }
        return out.trim()
    }

    fun sha256Hex(input: String): String {
        val digest = MessageDigest.getInstance("SHA-256").digest(input.toByteArray(Charsets.UTF_8))
        return digest.joinToString("") { "%02x".format(it) }
    }
}
