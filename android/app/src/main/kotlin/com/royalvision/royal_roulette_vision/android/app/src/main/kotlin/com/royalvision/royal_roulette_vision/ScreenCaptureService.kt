package com.royalvision.royal_roulette_vision

import android.app.*
import android.content.*
import android.content.pm.ServiceInfo
import android.hardware.display.*
import android.media.ImageReader
import android.media.projection.MediaProjection
import android.media.projection.MediaProjectionManager
import android.os.*
import android.util.DisplayMetrics
import android.util.Log
import android.view.WindowManager
import android.graphics.PixelFormat

class ScreenCaptureService : Service() {

    companion object {
        const val EXTRA_RESULT_CODE = "result_code"
        const val EXTRA_DATA = "result_data"
        const val ACTION_STOP = "royal_vision.STOP_CAPTURE"
        const val CHANNEL_ID = "royal_capture_channel"
        private const val TAG = "RoyalVisionCapture"
    }

    private var projection: MediaProjection? = null
    private var display: VirtualDisplay? = null
    private var reader: ImageReader? = null
    private var frameCount = 0L

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(
        intent: Intent?,
        flags: Int,
        startId: Int
    ): Int {

        if (intent?.action == ACTION_STOP) {
            stopCapture()
            return START_NOT_STICKY
        }

        if (projection != null) return START_NOT_STICKY

        val code = intent?.getIntExtra(EXTRA_RESULT_CODE, 0) ?: 0

        @Suppress("DEPRECATION")
        val data = if (Build.VERSION.SDK_INT >= 33) {
            intent?.getParcelableExtra(EXTRA_DATA, Intent::class.java)
        } else {
            intent?.getParcelableExtra(EXTRA_DATA)
        }

        if (code == 0 || data == null) {
            stopSelf()
            return START_NOT_STICKY
        }

        createNotificationChannel()

        val notification = Notification.Builder(this, CHANNEL_ID)
            .setContentTitle("Royal Vision AI")
            .setContentText("Live screen capture is active")
            .setSmallIcon(android.R.drawable.ic_menu_view)
            .setOngoing(true)
            .build()

        if (Build.VERSION.SDK_INT >= 29) {
            startForeground(
                3001,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PROJECTION
            )
        } else {
            startForeground(3001, notification)
        }

        try {
            val manager = getSystemService(
                Context.MEDIA_PROJECTION_SERVICE
            ) as MediaProjectionManager

            projection = manager.getMediaProjection(code, data)

            val metrics = DisplayMetrics()

            @Suppress("DEPRECATION")
            val wm = getSystemService(
                Context.WINDOW_SERVICE
            ) as WindowManager

            @Suppress("DEPRECATION")
            wm.defaultDisplay.getRealMetrics(metrics)

            reader = ImageReader.newInstance(
                metrics.widthPixels,
                metrics.heightPixels,
                PixelFormat.RGBA_8888,
                2
            )

            reader?.setOnImageAvailableListener({ source ->
                val image = source.acquireLatestImage()

                if (image != null) {
                    try {
                        frameCount++

                        if (frameCount == 1L || frameCount % 30L == 0L) {
                            Log.d(
                                TAG,
                                "Frames received: $frameCount"
                            )

                            MainActivity.sendFrameCount(frameCount)
                        }

                    } catch (e: Exception) {
                        Log.e(TAG, "Frame processing error", e)
                    } finally {
                        image.close()
                    }
                }
            }, Handler(Looper.getMainLooper()))

            projection?.registerCallback(
                object : MediaProjection.Callback() {
                    override fun onStop() {
                        stopCapture()
                    }
                },
                Handler(Looper.getMainLooper())
            )

            display = projection?.createVirtualDisplay(
                "RoyalVisionCapture",
                metrics.widthPixels,
                metrics.heightPixels,
                metrics.densityDpi,
                DisplayManager.VIRTUAL_DISPLAY_FLAG_AUTO_MIRROR,
                reader?.surface,
                null,
                null
            )

            Log.d(TAG, "Screen capture started")

        } catch (e: Exception) {
            Log.e(TAG, "Capture startup failed", e)
            stopCapture()
        }

        return START_NOT_STICKY
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= 26) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Royal Vision Capture",
                NotificationManager.IMPORTANCE_LOW
            )

            getSystemService(NotificationManager::class.java)
                .createNotificationChannel(channel)
        }
    }

    private fun stopCapture() {
        display?.release()
        display = null

        reader?.setOnImageAvailableListener(null, null)
        reader?.close()
        reader = null

        val oldProjection = projection
        projection = null
        oldProjection?.stop()

        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf()
    }

    override fun onDestroy() {
        display?.release()
        reader?.close()
        projection = null
        super.onDestroy()
    }
}
