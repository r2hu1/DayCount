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
    }

    override fun onReceive(context: Context, intent: Intent) {
        val appWidgetId = intent.getIntExtra(
            AppWidgetManager.EXTRA_APPWIDGET_ID,
            AppWidgetManager.INVALID_APPWIDGET_ID,
        )
        if (appWidgetId == AppWidgetManager.INVALID_APPWIDGET_ID) return

        val eventId = intent.getStringExtra(EXTRA_EVENT_ID)?.ifBlank { null }
        val style = intent.getStringExtra(EXTRA_STYLE)?.ifBlank { "minimal" } ?: "minimal"

        WidgetDataStore.saveConfig(
            context,
            appWidgetId,
            WidgetConfig(eventId = eventId, style = style),
        )
        // Clear pending fallback now that we bound this specific widget ID.
        WidgetDataStore.consumePendingConfig(context)

        val pending = goAsync()
        CoroutineScope(Dispatchers.Default).launch {
            try {
                val glanceId = GlanceAppWidgetManager(context).getGlanceIdBy(appWidgetId)
                DayCountWidget.widgetForStyle(style).update(context, glanceId)
            } catch (_: Exception) {
                DayCountWidget.updateAllStyles(context)
            } finally {
                pending.finish()
            }
        }
    }
}
