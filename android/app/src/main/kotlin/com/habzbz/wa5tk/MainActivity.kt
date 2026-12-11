package com.habzbz.wa5tk

import android.app.Activity
import android.content.Intent
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.OpenableColumns
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val channelName = "wa5tk/ringtone"
    private val pickCode = 4471
    private val fileCode = 4472
    private var pending: MethodChannel.Result? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // حتى تطلع شاشة المنبه فوك قفل الشاشة
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
        } else {
            @Suppress("DEPRECATION")
            window.addFlags(
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                    WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON
            )
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName).setMethodCallHandler { call, result ->
            when (call.method) {
                "pickRingtone" -> {
                    pending?.error("CANCELLED", "replaced", null)
                    pending = result
                    val intent = Intent(RingtoneManager.ACTION_RINGTONE_PICKER).apply {
                        putExtra(RingtoneManager.EXTRA_RINGTONE_TYPE, RingtoneManager.TYPE_ALARM or RingtoneManager.TYPE_RINGTONE)
                        putExtra(RingtoneManager.EXTRA_RINGTONE_SHOW_SILENT, false)
                        putExtra(RingtoneManager.EXTRA_RINGTONE_SHOW_DEFAULT, false)
                    }
                    @Suppress("DEPRECATION")
                    startActivityForResult(intent, pickCode)
                }
                "pickAudioFile" -> {
                    pending?.error("CANCELLED", "replaced", null)
                    pending = result
                    val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = "audio/*"
                    }
                    @Suppress("DEPRECATION")
                    startActivityForResult(intent, fileCode)
                }
                else -> result.notImplemented()
            }
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != pickCode && requestCode != fileCode) return
        val res = pending ?: return
        pending = null
        if (resultCode != Activity.RESULT_OK || data == null) {
            res.success(null)
            return
        }
        if (requestCode == fileCode) {
            val uri = data.data
            if (uri == null) {
                res.success(null)
                return
            }
            try {
                var name = "Audio"
                contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use { c ->
                    if (c.moveToFirst()) name = c.getString(0) ?: name
                }
                val title = if (name.contains('.')) name.substringBeforeLast('.') else name
                val ext = if (name.contains('.')) name.substringAfterLast('.') else "mp3"
                val dir = File(filesDir, "sounds")
                if (!dir.exists()) dir.mkdirs()
                val safe = title.replace(Regex("[^\\p{L}\\p{N}_ -]"), "_").take(60)
                val out = File(dir, "$safe.$ext")
                contentResolver.openInputStream(uri)?.use { input ->
                    out.outputStream().use { output -> input.copyTo(output) }
                }
                res.success(mapOf("path" to out.absolutePath, "title" to title))
            } catch (e: Exception) {
                res.error("COPY_FAILED", e.message, null)
            }
            return
        }
        @Suppress("DEPRECATION")
        val uri: Uri? = data.getParcelableExtra(RingtoneManager.EXTRA_RINGTONE_PICKED_URI)
        if (uri == null) {
            res.success(null)
            return
        }
        try {
            val title = RingtoneManager.getRingtone(this, uri)?.getTitle(this) ?: "Ringtone"
            val dir = File(filesDir, "ringtones")
            if (!dir.exists()) dir.mkdirs()
            val safe = title.replace(Regex("[^\\p{L}\\p{N}_ -]"), "_").take(60)
            val out = File(dir, "$safe.ogg")
            contentResolver.openInputStream(uri)?.use { input ->
                out.outputStream().use { output -> input.copyTo(output) }
            }
            res.success(mapOf("path" to out.absolutePath, "title" to title))
        } catch (e: Exception) {
            res.error("COPY_FAILED", e.message, null)
        }
    }
}
