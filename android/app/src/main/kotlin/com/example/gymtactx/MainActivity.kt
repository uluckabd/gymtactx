package com.example.gymtactx

import android.content.ClipData
import android.content.Intent
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "gymtactx/social")
            .setMethodCallHandler { call, result ->
                try {
                    val send = Intent(Intent.ACTION_SEND)
                    when (call.method) {
                        "text" -> {
                            send.type = "text/plain"
                            send.putExtra(Intent.EXTRA_TEXT, call.arguments as String)
                        }
                        "png" -> {
                            val dir = File(cacheDir, "social_png")
                            dir.mkdirs()
                            val cutoff = System.currentTimeMillis() - 86400000L
                            dir.listFiles()?.filter { it.lastModified() < cutoff }?.forEach { it.delete() }
                            val file = File.createTempFile("story_", ".png", dir)
                            file.writeBytes(call.arguments as ByteArray)
                            val uri = FileProvider.getUriForFile(this, "$packageName.social.files", file)
                            send.type = "image/png"
                            send.clipData = ClipData.newRawUri(null, uri)
                            send.putExtra(Intent.EXTRA_STREAM, uri)
                            send.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                        }
                        else -> return@setMethodCallHandler result.notImplemented()
                    }
                    startActivity(Intent.createChooser(send, null))
                    result.success(null)
                } catch (_: Exception) {
                    result.error("share_unavailable", null, null)
                }
            }
    }
}
