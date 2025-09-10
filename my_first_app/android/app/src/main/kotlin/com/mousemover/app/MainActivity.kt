package com.mousemover.app
import android.os.Bundle
import android.provider.Settings
import android.view.WindowManager
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "custom_brightness_channel"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getBrightness" -> {
                    try {
                        // Check if auto-brightness is enabled
                        val mode = Settings.System.getInt(
                            contentResolver,
                            Settings.System.SCREEN_BRIGHTNESS_MODE,
                            Settings.System.SCREEN_BRIGHTNESS_MODE_MANUAL
                        )

                        if (mode == Settings.System.SCREEN_BRIGHTNESS_MODE_AUTOMATIC) {
                            result.success(-1) // -1 means system auto-brightness
                        } else {
                            // Manual brightness (0-255) convert to 0.0-1.0
                            val systemBrightness = Settings.System.getInt(
                                contentResolver,
                                Settings.System.SCREEN_BRIGHTNESS,
                                127
                            )
                            val normalized = systemBrightness / 255.0
                            result.success(normalized)
                        }
                    } catch (e: Exception) {
                        result.success(-1)
                    }
                }

                "setBrightness" -> {
                    try {
                        val brightness = (call.argument<Double>("brightness"))?.toFloat() ?: -1f
                        val params = window.attributes

                        if (brightness < 0f) {
                            // Restore system default (auto or manual system setting)
                            params.screenBrightness = WindowManager.LayoutParams.BRIGHTNESS_OVERRIDE_NONE
                        } else {
                            // Apply manual override
                            params.screenBrightness = brightness.coerceIn(0f, 1f)
                        }
                        window.attributes = params
                        result.success(null)
                    } catch (e: Exception) {
                        result.error("ERROR", "Failed to set brightness: ${e.message}", null)
                    }
                }

                else -> result.notImplemented()
            }
        }
    }
}
