package com.voyzer.daycount.widgets

import android.appwidget.AppWidgetManager
import android.content.Context
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.GlanceAppWidgetReceiver

abstract class BaseDayCountWidgetReceiver : GlanceAppWidgetReceiver() {
    abstract val defaultStyle: String

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        val peeked = WidgetDataStore.peekPendingConfig(context)
        if (peeked != null && peeked.style == defaultStyle) {
            val pending = WidgetDataStore.consumePendingConfig(context)
            if (pending != null) {
                appWidgetIds.forEach { id ->
                    val existing = WidgetDataStore.readConfig(context, id, defaultStyle = defaultStyle)
                    if (existing.eventId == null && existing.accent == "auto") {
                        WidgetDataStore.saveConfig(
                            context,
                            id,
                            pending.copy(style = defaultStyle),
                        )
                    }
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

class DayCountWidgetReceiver : BaseDayCountWidgetReceiver() {
    override val defaultStyle: String = "minimal"
    override val glanceAppWidget: GlanceAppWidget = DayCountWidget()
}

class DayCountPastelWidgetReceiver : BaseDayCountWidgetReceiver() {
    override val defaultStyle: String = "pastel"
    override val glanceAppWidget: GlanceAppWidget = DayCountPastelWidget()
}

class DayCountBoldWidgetReceiver : BaseDayCountWidgetReceiver() {
    override val defaultStyle: String = "bold"
    override val glanceAppWidget: GlanceAppWidget = DayCountBoldWidget()
}

class DayCountWideWidgetReceiver : BaseDayCountWidgetReceiver() {
    override val defaultStyle: String = "minimal"
    override val glanceAppWidget: GlanceAppWidget = DayCountWideWidget()
}

class DayCountWidePastelWidgetReceiver : BaseDayCountWidgetReceiver() {
    override val defaultStyle: String = "pastel"
    override val glanceAppWidget: GlanceAppWidget = DayCountWidePastelWidget()
}

class DayCountWideBoldWidgetReceiver : BaseDayCountWidgetReceiver() {
    override val defaultStyle: String = "bold"
    override val glanceAppWidget: GlanceAppWidget = DayCountWideBoldWidget()
}

class DayCountListWidgetReceiver : BaseDayCountWidgetReceiver() {
    override val defaultStyle: String = "list"
    override val glanceAppWidget: GlanceAppWidget = DayCountListWidget()
}
