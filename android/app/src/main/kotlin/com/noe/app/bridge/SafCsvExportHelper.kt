package com.noe.app.bridge

import android.app.Activity
import android.content.Intent
import android.net.Uri
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import org.json.JSONObject

/**
 * Android Storage Access Framework (`ACTION_CREATE_DOCUMENT`) CSV exporter (`ARCHITECTURE.md §4.3`).
 */
class SafCsvExportHelper(private val activity: Activity) {
    private var pendingContent: String? = null
    private var pendingResult: MethodChannel.Result? = null

    fun launchCreateDocument(fileName: String, csvContent: String, result: MethodChannel.Result) {
        if (pendingResult != null) {
            result.success(errorEnvelope("SAF_BUSY", "Another CSV save dialog is already open."))
            return
        }
        pendingContent = csvContent
        pendingResult = result
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "text/csv"
            putExtra(Intent.EXTRA_TITLE, fileName)
        }
        runCatching {
            @Suppress("DEPRECATION")
            activity.startActivityForResult(intent, REQUEST_CODE_SAF_CSV)
        }.onFailure {
            pendingContent = null
            pendingResult = null
            result.success(errorEnvelope("SAF_WRITE_ERROR", "Could not open Android file saver."))
        }
    }

    fun handleActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST_CODE_SAF_CSV) return false
        val callback = pendingResult ?: return true
        val content = pendingContent.orEmpty()
        pendingResult = null
        pendingContent = null

        val uri: Uri? = if (resultCode == Activity.RESULT_OK) data?.data else null
        if (uri == null) {
            callback.success(errorEnvelope("SAF_CANCELLED", "CSV save cancelled by user."))
            return true
        }
        runCatching {
            val bytes = content.toByteArray(Charsets.UTF_8)
            activity.contentResolver.openOutputStream(uri, "wt")?.use { out ->
                out.write(bytes)
                out.flush()
            } ?: error("Output stream unavailable")
            val payload = JSONObject().apply {
                put("fileUri", uri.toString())
                put("bytesWritten", bytes.size)
            }
            val root = JSONObject().apply {
                put("success", true)
                put("message", "CSV saved via Android SAF.")
                put("data", payload)
                put("errors", JSONObject.NULL)
            }
            callback.success(root.toString())
        }.onFailure {
            callback.success(errorEnvelope("SAF_WRITE_ERROR", "Failed to write CSV file to selected folder."))
        }
        return true
    }

    private fun errorEnvelope(code: String, message: String): String {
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

    companion object {
        const val REQUEST_CODE_SAF_CSV = 7104
    }
}
