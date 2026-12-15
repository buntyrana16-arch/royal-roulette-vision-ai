
package com.royalvision.royal_roulette_vision

import android.content.Context
import android.content.Intent
import android.media.projection.MediaProjectionManager
import android.app.Activity
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val CHANNEL = "royal_vision/capture"
    private val CAPTURE_REQUEST_CODE = 9001
    private var pendingResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->

            when (call.method) {
                "startCapture" -> {
                    if (pendingResult != null) {
                        result.error("BUSY", "Request already running", null)
                        return@setMethodCallHandler
                    }

                    try {
                        val manager = getSystemService(
                            Context.MEDIA_PROJECTION_SERVICE
                        ) as MediaProjectionManager

                        pendingResult = result

                        @Suppress("DEPRECATION")
                        startActivityForResult(
                            manager.createScreenCaptureIntent(),
                            CAPTURE_REQUEST_CODE
                        )

                    } catch (e: Exception) {
                        pendingResult = null
                        result.error("CAPTURE_ERROR", e.message, null)
                    }
                }

                "stopCapture" -> {
                    result.success("No capture service is running yet.")
                }

                else -> result.notImplemented()
            }
        }
    }

    @Deprecated("Deprecated Android API")
    override fun onActivityResult(
        requestCode: Int,
        resultCode: Int,
        data: Intent?
    ) {
        super.onActivityResult(requestCode, resultCode, data)

        if (requestCode == CAPTURE_REQUEST_CODE) {
            val callback = pendingResult
            pendingResult = null

            if (resultCode == Activity.RESULT_OK && data != null) {
                callback?.success(
                    "Screen capture permission granted. Capture service integration is next."
                )
            } else {
                callback?.error(
                    "CAPTURE_DENIED",
                    "Screen capture permission denied",
                    null
                )
            }
        }
    }
}
