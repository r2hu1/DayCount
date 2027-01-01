package com.voyzer.daycount

import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.provider.Settings
import androidx.core.splashscreen.SplashScreen.Companion.installSplashScreen
import com.voyzer.daycount.widgets.WidgetRefreshScheduler
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        installSplashScreen()
        super.onCreate(savedInstanceState)
        // Ensure midnight refresh and WorkManager fallback are armed on launch.
        WidgetRefreshScheduler.scheduleNextMidnight(applicationContext)
        WidgetRefreshScheduler.ensurePeriodicWork(applicationContext)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.voyzer.daycount/system",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "openBatterySettings" -> {
                    val intent = Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
                    startActivity(intent)
                    result.success(true)
                }
                "openExternalUrl" -> {
                    val url = call.argument<String>("url")
                    if (url != null && url.startsWith("https://")) {
                        startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)))
                        result.success(true)
                    } else {
                        result.error("INVALID_URL", "Expected https URL", null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }
}
