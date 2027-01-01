package com.voyzer.daycount

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.provider.Settings
import androidx.core.splashscreen.SplashScreen.Companion.installSplashScreen
import com.voyzer.daycount.widgets.DayCountBoldWidgetReceiver
import com.voyzer.daycount.widgets.DayCountListWidgetReceiver
import com.voyzer.daycount.widgets.DayCountPastelWidgetReceiver
import com.voyzer.daycount.widgets.DayCountWideBoldWidgetReceiver
import com.voyzer.daycount.widgets.DayCountWidePastelWidgetReceiver
import com.voyzer.daycount.widgets.DayCountWideWidgetReceiver
import com.voyzer.daycount.widgets.DayCountWidgetReceiver
import com.voyzer.daycount.widgets.WidgetDataStore
import com.voyzer.daycount.widgets.WidgetPinSuccessReceiver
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

        // Handle long-press -> Reconfigure cleanly without blocking widget placement.
        if (intent?.action == AppWidgetManager.ACTION_APPWIDGET_CONFIGURE) {
            val appWidgetId = intent.getIntExtra(
                AppWidgetManager.EXTRA_APPWIDGET_ID,
                AppWidgetManager.INVALID_APPWIDGET_ID,
            )
            if (appWidgetId != AppWidgetManager.INVALID_APPWIDGET_ID) {
                val resultValue = Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
                setResult(RESULT_OK, resultValue)
                intent.data = Uri.parse("daycount://widgets?appWidgetId=$appWidgetId")
            }
        }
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
                "pinWidget" -> {
                    val eventId = call.argument<String>("eventId")?.ifBlank { null }
                    val style = call.argument<String>("style")?.ifBlank { "minimal" } ?: "minimal"
                    val size = call.argument<String>("size")?.ifBlank { "small" } ?: "small"
                    val accent = call.argument<String>("accent")?.ifBlank { "auto" } ?: "auto"
                    val appWidgetManager = AppWidgetManager.getInstance(applicationContext)
                    if (!appWidgetManager.isRequestPinAppWidgetSupported) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    val isWide = size == "wide"
                    val receiverClass = when {
                        style == "list" || size == "list" -> DayCountListWidgetReceiver::class.java
                        isWide && style == "pastel" -> DayCountWidePastelWidgetReceiver::class.java
                        isWide && style == "bold" -> DayCountWideBoldWidgetReceiver::class.java
                        isWide -> DayCountWideWidgetReceiver::class.java
                        style == "pastel" -> DayCountPastelWidgetReceiver::class.java
                        style == "bold" -> DayCountBoldWidgetReceiver::class.java
                        else -> DayCountWidgetReceiver::class.java
                    }
                    WidgetDataStore.savePendingConfig(applicationContext, eventId, style, accent)
                    val callbackIntent = Intent(
                        applicationContext,
                        WidgetPinSuccessReceiver::class.java,
                    ).apply {
                        action = WidgetPinSuccessReceiver.ACTION_PIN_SUCCESS
                        putExtra(WidgetPinSuccessReceiver.EXTRA_EVENT_ID, eventId ?: "")
                        putExtra(WidgetPinSuccessReceiver.EXTRA_STYLE, style)
                        putExtra(WidgetPinSuccessReceiver.EXTRA_SIZE, size)
                        putExtra(WidgetPinSuccessReceiver.EXTRA_ACCENT, accent)
                    }
                    val requestCode = ((eventId ?: "default") + "_" + size + "_" + style + "_" + accent).hashCode()
                    val successCallback = PendingIntent.getBroadcast(
                        applicationContext,
                        requestCode,
                        callbackIntent,
                        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE,
                    )
                    val ok = appWidgetManager.requestPinAppWidget(
                        ComponentName(applicationContext, receiverClass),
                        null,
                        successCallback,
                    )
                    result.success(ok)
                }
                else -> result.notImplemented()
            }
        }
    }
}
