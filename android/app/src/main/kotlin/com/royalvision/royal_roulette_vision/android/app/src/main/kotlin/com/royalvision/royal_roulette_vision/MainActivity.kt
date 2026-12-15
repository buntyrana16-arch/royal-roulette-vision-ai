
package com.royalvision.royal_roulette_vision

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.media.projection.MediaProjectionManager
import android.os.Build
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
                        result.error(
                            "BUSY",
                            "Capture permission request already running",
                            null
                        )
                        return@setMethodCallHandler
                    }

                    try {
                        val manager = getSystemService(
                            Context.MEDIA_PROJECTION_SERVICE
                        ) as MediaProjectionManager

                        pendingResult = result

                        startActivityForResult(
                            manager.createScreenCaptureIntent(),
                            CAPTURE_REQUEST_CODE
                        )

                    } catch (e: Exception) {
                        pendingResult = null
                        result.error(
                            "CAPTURE_ERROR",
                            e.message,
                            null
                        )
                    }
                }

                "stopCapture" -> {
                    try {
                        val intent = Intent(
                            this,
                            ScreenCaptureService::class.java
                        ).apply {
                            action = ScreenCaptureService.ACTION_STOP
                        }

                        startService(intent)
                        result.success("Screen capture stop requested")

                    } catch (e: Exception) {
                        result.error(
                            "STOP_ERROR",
                            e.message,
                            null
                        )
                    }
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

        if (requestCode != CAPTURE_REQUEST_CODE) return

        val callback = pendingResult
        pendingResult = null

        if (resultCode != Activity.RESULT_OK || data == null) {
            callback?.error(
                "CAPTURE_DENIED",
                "Screen capture permission denied",
                null
            )
            return
        }

        try {
            val serviceIntent = Intent(
                this,
                ScreenCaptureService::class.java
            ).apply {
                putExtra(
                    ScreenCaptureService.EXTRA_RESULT_CODE,
                    resultCode
                )
                putExtra(
                    ScreenCaptureService.EXTRA_DATA,
                    data
                )
            }

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                startForegroundService(serviceIntent)
            } else {
                startService(serviceIntent)
            }

            callback?.success(
                "Screen capture service start requested"
            )

        } catch (e: Exception) {
            callback?.error(
                "SERVICE_START_ERROR",
                e.message,
                null
            )
        }
    }
}
