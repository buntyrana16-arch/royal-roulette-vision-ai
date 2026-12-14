
package com.royalvision.royal_roulette_vision

import android.content.Context
import android.media.projection.MediaProjectionManager
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import androidx.activity.result.contract.ActivityResultContracts

class MainActivity : FlutterActivity() {

    private val CHANNEL = "royal_vision/capture"
    private var pendingResult: MethodChannel.Result? = null

    private val screenCaptureLauncher =
        registerForActivityResult(ActivityResultContracts.StartActivityForResult()) { result ->

            val callback = pendingResult
            pendingResult = null

            if (result.resultCode == RESULT_OK && result.data != null) {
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

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->

            when (call.method) {
                "startCapture" -> {
                    if (pendingResult != null) {
                        result.error("BUSY", "Permission request already running", null)
                        return@setMethodCallHandler
                    }

                    try {
                        val manager = getSystemService(
                            Context.MEDIA_PROJECTION_SERVICE
                        ) as MediaProjectionManager

                        pendingResult = result
                        screenCaptureLauncher.launch(
                            manager.createScreenCaptureIntent()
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
}
