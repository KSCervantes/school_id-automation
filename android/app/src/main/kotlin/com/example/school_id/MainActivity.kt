package com.example.school_id

import android.content.ContentValues
import android.media.MediaScannerConnection
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.io.IOException

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL_NAME,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "saveToDownloads" -> {
                    val fileName = call.argument<String>("fileName")
                    val mimeType =
                        call.argument<String>("mimeType") ?: "application/octet-stream"
                    val bytes = call.argument<ByteArray>("bytes")

                    if (fileName.isNullOrBlank() || bytes == null) {
                        result.error(
                            "invalid_args",
                            "fileName and bytes are required.",
                            null,
                        )
                        return@setMethodCallHandler
                    }

                    try {
                        result.success(saveToDownloads(fileName, mimeType, bytes))
                    } catch (error: Exception) {
                        result.error("save_failed", error.message, null)
                    }
                }

                else -> result.notImplemented()
            }
        }
    }

    private fun saveToDownloads(
        fileName: String,
        mimeType: String,
        bytes: ByteArray,
    ): String {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            saveToDownloadsMediaStore(fileName, mimeType, bytes)
        } else {
            saveToDownloadsLegacy(fileName, mimeType, bytes)
        }
    }

    private fun saveToDownloadsMediaStore(
        fileName: String,
        mimeType: String,
        bytes: ByteArray,
    ): String {
        val resolver = applicationContext.contentResolver
        val relativeFolder = "${Environment.DIRECTORY_DOWNLOADS}/$DOWNLOADS_SUBFOLDER"
        val values =
            ContentValues().apply {
                put(MediaStore.MediaColumns.DISPLAY_NAME, fileName)
                put(MediaStore.MediaColumns.MIME_TYPE, mimeType)
                put(MediaStore.MediaColumns.RELATIVE_PATH, relativeFolder)
                put(MediaStore.MediaColumns.IS_PENDING, 1)
            }

        val uri =
            resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
                ?: throw IOException("Could not create Downloads entry.")

        resolver.openOutputStream(uri)?.use { stream ->
            stream.write(bytes)
            stream.flush()
        } ?: throw IOException("Could not open Downloads output stream.")

        values.clear()
        values.put(MediaStore.MediaColumns.IS_PENDING, 0)
        resolver.update(uri, values, null, null)

        return "/storage/emulated/0/Download/$DOWNLOADS_SUBFOLDER/$fileName"
    }

    private fun saveToDownloadsLegacy(
        fileName: String,
        mimeType: String,
        bytes: ByteArray,
    ): String {
        val downloadsDir =
            Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
        val targetDir = File(downloadsDir, DOWNLOADS_SUBFOLDER)
        if (!targetDir.exists() && !targetDir.mkdirs()) {
            throw IOException("Could not create Downloads folder.")
        }

        val targetFile = File(targetDir, fileName)
        FileOutputStream(targetFile).use { stream ->
            stream.write(bytes)
            stream.flush()
        }

        MediaScannerConnection.scanFile(
            applicationContext,
            arrayOf(targetFile.absolutePath),
            arrayOf(mimeType),
            null,
        )

        return targetFile.absolutePath
    }

    companion object {
        private const val CHANNEL_NAME = "nemsu_lianga_id/files"
        private const val DOWNLOADS_SUBFOLDER = "NEMSU Lianga IDs"
    }
}
