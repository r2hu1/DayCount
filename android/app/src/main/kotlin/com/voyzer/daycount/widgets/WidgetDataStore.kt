package com.voyzer.daycount.widgets

import android.content.Context
import org.json.JSONObject
import java.time.LocalDate
import java.time.temporal.ChronoUnit

data class WidgetEventItem(
    val id: String,
    val title: String,
    val icon: String,
    val colorKey: String,
    val effectiveMode: String,
    val targetDateIso: String,
    val resolvedDateIso: String,
    val signedDaysDelta: Int,
    val absDays: Int,
    val primaryText: String,
    val unitLabel: String,
    val isPinned: Boolean,
)

data class WidgetSnapshot(
    val computedForDate: String,
    val themeMode: String,
    val events: List<WidgetEventItem>,
)

object WidgetDataStore {
    private const val PREFS_NAME = "HomeWidgetPreferences"
    private const val SNAPSHOT_KEY = "daycount_snapshot_v1"

    fun readSnapshot(context: Context, today: LocalDate = LocalDate.now()): WidgetSnapshot {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val raw = prefs.getString(SNAPSHOT_KEY, null)
            ?: return WidgetSnapshot(today.toString(), "system", emptyList())

        return try {
            val root = JSONObject(raw)
            val computedFor = root.optString("computedForDate", today.toString())
            val themeMode = root.optString("themeMode", "system")
            val array = root.optJSONArray("events")
            val needsRolloverRecompute = computedFor != today.toString()

            val items = mutableListOf<WidgetEventItem>()
            if (array != null) {
                for (i in 0 until array.length()) {
                    val obj = array.getJSONObject(i)
                    val resolvedIso = obj.optString("resolvedDate", obj.optString("targetDate"))
                    var signedDelta = obj.optInt("signedDaysDelta", 0)
                    var primary = obj.optString("primaryText", "0")
                    var unit = obj.optString("unitLabel", "DAYS LEFT")
                    var effectiveMode = obj.optString("effectiveMode", "until")

                    if (needsRolloverRecompute && resolvedIso.isNotEmpty()) {
                        val resolvedDate = LocalDate.parse(resolvedIso)
                        signedDelta = ChronoUnit.DAYS.between(today, resolvedDate).toInt()
                        val abs = kotlin.math.abs(signedDelta)
                        primary = abs.toString()
                        if (signedDelta == 0) {
                            unit = "TODAY"
                        } else if (signedDelta > 0) {
                            effectiveMode = "until"
                            unit = if (abs == 1) "DAY LEFT" else "DAYS LEFT"
                        } else {
                            effectiveMode = "since"
                            unit = if (abs == 1) "DAY SINCE" else "DAYS SINCE"
                        }
                    }

                    items.add(
                        WidgetEventItem(
                            id = obj.optString("id"),
                            title = obj.optString("title"),
                            icon = obj.optString("icon", "calendar"),
                            colorKey = obj.optString("colorKey", "ocean"),
                            effectiveMode = effectiveMode,
                            targetDateIso = obj.optString("targetDate"),
                            resolvedDateIso = resolvedIso,
                            signedDaysDelta = signedDelta,
                            absDays = kotlin.math.abs(signedDelta),
                            primaryText = primary,
                            unitLabel = unit,
                            isPinned = obj.optBoolean("isPinned", false),
                        ),
                    )
                }
            }
            WidgetSnapshot(computedFor, themeMode, items)
        } catch (_: Exception) {
            WidgetSnapshot(today.toString(), "system", emptyList())
        }
    }

    fun accentHexForKey(key: String): Long = when (key) {
        "ocean" -> 0xFF0A84FF
        "coral" -> 0xFFFF5E4D
        "emerald" -> 0xFF22A06B
        "amber" -> 0xFFE59500
        "indigo" -> 0xFF5E5CE6
        "rose" -> 0xFFE64980
        "slate" -> 0xFF3A3A40
        "teal" -> 0xFF0D9488
        "violet" -> 0xFF7C3AED
        "sky" -> 0xFF0284C7
        "sage" -> 0xFF4D7C0F
        "terracotta" -> 0xFFC2410C
        else -> 0xFF0A84FF
    }
}
