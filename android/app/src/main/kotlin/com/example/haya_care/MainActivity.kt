package com.example.haya_care

import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "haya_care/launcher")
            .setMethodCallHandler { call, result ->
                if (call.method == "openGmail") {
                    val to = call.argument<String>("to") ?: ""
                    val subject = call.argument<String>("subject") ?: ""
                    val uri = Uri.parse("mailto:${Uri.encode(to)}?subject=${Uri.encode(subject)}")
                    try {
                        val gmailIntent = Intent(Intent.ACTION_SENDTO, uri).apply {
                            setPackage("com.google.android.gm")
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        }
                        startActivity(gmailIntent)
                        result.success(true)
                    } catch (_: Exception) {
                        try {
                            val fallback = Intent(Intent.ACTION_SENDTO, uri).apply {
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(fallback)
                            result.success(true)
                        } catch (_: Exception) {
                            result.success(false)
                        }
                    }
                } else {
                    result.notImplemented()
                }
            }
    }
}
