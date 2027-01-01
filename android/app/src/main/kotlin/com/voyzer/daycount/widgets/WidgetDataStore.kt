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
    val gradientColors: IntArray? = null,
    val gradientAngle: Float = 135f,
    val gradientIsDark: Boolean = false,
)

data class WidgetSnapshot(
    val computedForDate: String,
    val themeMode: String,
    val events: List<WidgetEventItem>,
)

data class WidgetConfig(
    val eventId: String?,
    val style: String,
)

object WidgetDataStore {
    private const val PREFS_NAME = "HomeWidgetPreferences"
    private const val SNAPSHOT_KEY = "daycount_snapshot_v1"
    private const val CONFIG_PREFIX = "widget_config_"
    private const val PENDING_EVENT_KEY = "pending_widget_event_id"
    private const val PENDING_STYLE_KEY = "pending_widget_style"

    fun readConfig(
        context: Context,
        appWidgetId: Int,
        defaultStyle: String = "minimal",
    ): WidgetConfig {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val raw = prefs.getString("$CONFIG_PREFIX$appWidgetId", null)
        if (raw != null) {
            return try {
                val obj = JSONObject(raw)
                val eventId = obj.optString("eventId", "").ifBlank { null }
                val style = obj.optString("style", defaultStyle).ifBlank { defaultStyle }
                WidgetConfig(eventId = eventId, style = style)
            } catch (_: Exception) {
                WidgetConfig(eventId = null, style = defaultStyle)
            }
        }
        return WidgetConfig(eventId = null, style = defaultStyle)
    }

    fun saveConfig(context: Context, appWidgetId: Int, config: WidgetConfig) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val obj = JSONObject().apply {
            put("eventId", config.eventId ?: "")
            put("style", config.style)
        }
        prefs.edit().putString("$CONFIG_PREFIX$appWidgetId", obj.toString()).apply()
    }

    fun deleteConfig(context: Context, appWidgetId: Int) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit().remove("$CONFIG_PREFIX$appWidgetId").apply()
    }

    fun savePendingConfig(context: Context, eventId: String?, style: String) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit()
            .putString(PENDING_EVENT_KEY, eventId ?: "")
            .putString(PENDING_STYLE_KEY, style)
            .apply()
    }

    fun consumePendingConfig(context: Context): WidgetConfig? {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val hasPending = prefs.contains(PENDING_STYLE_KEY) || prefs.contains(PENDING_EVENT_KEY)
        if (!hasPending) return null
        val eventId = prefs.getString(PENDING_EVENT_KEY, "")?.ifBlank { null }
        val style = prefs.getString(PENDING_STYLE_KEY, "minimal")?.ifBlank { "minimal" } ?: "minimal"
        prefs.edit()
            .remove(PENDING_EVENT_KEY)
            .remove(PENDING_STYLE_KEY)
            .apply()
        return WidgetConfig(eventId = eventId, style = style)
    }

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

                    val gradArray = obj.optJSONArray("gradientColors")
                    val gradColors = if (gradArray != null && gradArray.length() >= 2) {
                        IntArray(gradArray.length()) { idx -> gradArray.getInt(idx) }
                    } else {
                        null
                    }
                    val gradAngle = obj.optDouble("gradientAngle", 135.0).toFloat()
                    val gradIsDark = obj.optBoolean("gradientIsDark", false)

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
                            gradientColors = gradColors,
                            gradientAngle = gradAngle,
                            gradientIsDark = gradIsDark,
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
