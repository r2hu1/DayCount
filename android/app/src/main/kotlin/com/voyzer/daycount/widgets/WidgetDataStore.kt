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
    val mode: String,
    val effectiveMode: String,
    val targetDateIso: String,
    val resolvedDateIso: String,
    val startDateIso: String?,
    val progress: Float?,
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
    val accent: String = "auto",
)

object WidgetDataStore {
    private const val PREFS_NAME = "HomeWidgetPreferences"
    private const val SNAPSHOT_KEY = "daycount_snapshot_v1"
    private const val CONFIG_PREFIX = "widget_config_"
    private const val PENDING_EVENT_KEY = "pending_widget_event_id"
    private const val PENDING_STYLE_KEY = "pending_widget_style"
    private const val PENDING_ACCENT_KEY = "pending_widget_accent"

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
                    .let { if (it == "compact") "minimal" else it }
                val accent = obj.optString("accent", "auto").ifBlank { "auto" }
                WidgetConfig(eventId = eventId, style = style, accent = accent)
            } catch (_: Exception) {
                WidgetConfig(eventId = null, style = defaultStyle, accent = "auto")
            }
        }
        return WidgetConfig(eventId = null, style = defaultStyle, accent = "auto")
    }

    fun saveConfig(context: Context, appWidgetId: Int, config: WidgetConfig) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val obj = JSONObject().apply {
            put("eventId", config.eventId ?: "")
            put("style", if (config.style == "compact") "minimal" else config.style)
            put("accent", config.accent.ifBlank { "auto" })
        }
        prefs.edit().putString("$CONFIG_PREFIX$appWidgetId", obj.toString()).apply()
    }

    fun deleteConfig(context: Context, appWidgetId: Int) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit().remove("$CONFIG_PREFIX$appWidgetId").apply()
    }

    fun savePendingConfig(
        context: Context,
        eventId: String?,
        style: String,
        accent: String = "auto",
    ) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit()
            .putString(PENDING_EVENT_KEY, eventId ?: "")
            .putString(PENDING_STYLE_KEY, if (style == "compact") "minimal" else style)
            .putString(PENDING_ACCENT_KEY, accent.ifBlank { "auto" })
            .apply()
    }

    fun peekPendingConfig(context: Context): WidgetConfig? {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val hasPending = prefs.contains(PENDING_STYLE_KEY) ||
            prefs.contains(PENDING_EVENT_KEY) ||
            prefs.contains(PENDING_ACCENT_KEY)
        if (!hasPending) return null
        val eventId = prefs.getString(PENDING_EVENT_KEY, "")?.ifBlank { null }
        val style = prefs.getString(PENDING_STYLE_KEY, "minimal")?.ifBlank { "minimal" } ?: "minimal"
        val accent = prefs.getString(PENDING_ACCENT_KEY, "auto")?.ifBlank { "auto" } ?: "auto"
        return WidgetConfig(
            eventId = eventId,
            style = if (style == "compact") "minimal" else style,
            accent = accent,
        )
    }

    fun consumePendingConfig(context: Context): WidgetConfig? {
        val cfg = peekPendingConfig(context) ?: return null
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit()
            .remove(PENDING_EVENT_KEY)
            .remove(PENDING_STYLE_KEY)
            .remove(PENDING_ACCENT_KEY)
            .apply()
        return cfg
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
                    val mode = obj.optString("mode", obj.optString("effectiveMode", "until"))
                    val resolvedIso = obj.optString("resolvedDate", obj.optString("targetDate"))
                    val startIso = obj.optString("startDate", "").ifBlank { null }
                    var signedDelta = obj.optInt("signedDaysDelta", 0)
                    var primary = obj.optString("primaryText", "0")
                    var unit = obj.optString("unitLabel", "days")
                    var effectiveMode = obj.optString("effectiveMode", mode)
                    val progressVal = if (obj.has("progress") && !obj.isNull("progress")) {
                        obj.optDouble("progress").toFloat()
                    } else {
                        null
                    }

                    if (needsRolloverRecompute && resolvedIso.isNotEmpty()) {
                        val resolvedDate = LocalDate.parse(resolvedIso)
                        signedDelta = ChronoUnit.DAYS.between(today, resolvedDate).toInt()
                        val abs = kotlin.math.abs(signedDelta)
                        primary = abs.toString()
                        if (signedDelta == 0) {
                            unit = "today"
                        } else if (signedDelta > 0) {
                            effectiveMode = "until"
                            unit = if (abs == 1) "day" else "days"
                        } else {
                            effectiveMode = "since"
                            unit = if (abs == 1) "day" else "days"
                        }
                    }

                    val computedProgress = progressVal ?: if (mode == "until" && !startIso.isNullOrEmpty() && resolvedIso.isNotEmpty()) {
                        try {
                            val s = LocalDate.parse(startIso)
                            val t = LocalDate.parse(resolvedIso)
                            val total = ChronoUnit.DAYS.between(s, t).toFloat()
                            val elapsed = ChronoUnit.DAYS.between(s, today).toFloat()
                            if (total > 0f) (elapsed / total).coerceIn(0f, 1f) else null
                        } catch (_: Exception) {
                            null
                        }
                    } else {
                        null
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
                            colorKey = obj.optString("colorKey", "auto"),
                            mode = mode,
                            effectiveMode = effectiveMode,
                            targetDateIso = obj.optString("targetDate"),
                            resolvedDateIso = resolvedIso,
                            startDateIso = startIso,
                            progress = computedProgress,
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
}
