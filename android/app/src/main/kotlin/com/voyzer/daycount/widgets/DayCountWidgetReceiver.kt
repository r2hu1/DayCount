package com.voyzer.daycount.widgets

import android.appwidget.AppWidgetManager
import android.content.Context
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.GlanceAppWidgetReceiver

class DayCountWidgetReceiver : GlanceAppWidgetReceiver() {
    override val glanceAppWidget: GlanceAppWidget = DayCountWidget()

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        val pending = WidgetDataStore.consumePendingConfig(context)
        if (pending != null) {
            appWidgetIds.forEach { id ->
                val existing = WidgetDataStore.readConfig(context, id)
                if (existing.eventId == null && existing.style == "minimal") {
                    WidgetDataStore.saveConfig(context, id, pending)
                }
            }
        }
        super.onUpdate(context, appWidgetManager, appWidgetIds)
    }

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        appWidgetIds.forEach { id -> WidgetDataStore.deleteConfig(context, id) }
        super.onDeleted(context, appWidgetIds)
    }
}

class DayCountPastelWidgetReceiver : GlanceAppWidgetReceiver() {
    override val glanceAppWidget: GlanceAppWidget = DayCountPastelWidget()

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        appWidgetIds.forEach { id -> WidgetDataStore.deleteConfig(context, id) }
        super.onDeleted(context, appWidgetIds)
    }
}

class DayCountBoldWidgetReceiver : GlanceAppWidgetReceiver() {
    override val glanceAppWidget: GlanceAppWidget = DayCountBoldWidget()

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        appWidgetIds.forEach { id -> WidgetDataStore.deleteConfig(context, id) }
        super.onDeleted(context, appWidgetIds)
    }
}

class DayCountListWidgetReceiver : GlanceAppWidgetReceiver() {
    override val glanceAppWidget: GlanceAppWidget = DayCountListWidget()

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        appWidgetIds.forEach { id -> WidgetDataStore.deleteConfig(context, id) }
        super.onDeleted(context, appWidgetIds)
    }
}
