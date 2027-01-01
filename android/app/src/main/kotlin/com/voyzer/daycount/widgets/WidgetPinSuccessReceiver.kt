package com.voyzer.daycount.widgets

import android.appwidget.AppWidgetManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import androidx.glance.appwidget.GlanceAppWidgetManager
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch

class WidgetPinSuccessReceiver : BroadcastReceiver() {
    companion object {
        const val ACTION_PIN_SUCCESS = "com.voyzer.daycount.ACTION_WIDGET_PIN_SUCCESS"
        const val EXTRA_EVENT_ID = "extra_event_id"
        const val EXTRA_STYLE = "extra_style"
        const val EXTRA_SIZE = "extra_size"
        const val EXTRA_ACCENT = "extra_accent"
    }

    override fun onReceive(context: Context, intent: Intent) {
        val appWidgetId = intent.getIntExtra(
            AppWidgetManager.EXTRA_APPWIDGET_ID,
            AppWidgetManager.INVALID_APPWIDGET_ID,
        )
        if (appWidgetId == AppWidgetManager.INVALID_APPWIDGET_ID) return

        val eventId = intent.getStringExtra(EXTRA_EVENT_ID)?.ifBlank { null }
        val style = intent.getStringExtra(EXTRA_STYLE)?.ifBlank { "minimal" } ?: "minimal"
        val size = intent.getStringExtra(EXTRA_SIZE)?.ifBlank { "small" } ?: "small"
        val accent = intent.getStringExtra(EXTRA_ACCENT)?.ifBlank { "auto" } ?: "auto"

        WidgetDataStore.saveConfig(
            context,
            appWidgetId,
            WidgetConfig(eventId = eventId, style = style, accent = accent),
        )
        WidgetDataStore.consumePendingConfig(context)

        val pending = goAsync()
        CoroutineScope(Dispatchers.Default).launch {
            try {
                val glanceId = GlanceAppWidgetManager(context).getGlanceIdBy(appWidgetId)
                DayCountWidget.widgetForStyle(style, isWide = size == "wide").update(context, glanceId)
            } catch (_: Exception) {
                DayCountWidget.updateAllStyles(context)
            } finally {
                pending.finish()
            }
        }
    }
}
