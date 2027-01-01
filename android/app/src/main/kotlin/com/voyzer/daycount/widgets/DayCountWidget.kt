package com.voyzer.daycount.widgets

import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.Shader
import android.net.Uri
import kotlin.math.cos
import kotlin.math.sin
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.DpSize
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.GlanceTheme
import androidx.glance.ImageProvider
import androidx.glance.LocalSize
import androidx.glance.action.clickable
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.GlanceAppWidgetManager
import androidx.glance.appwidget.SizeMode
import androidx.glance.appwidget.action.actionStartActivity
import androidx.glance.appwidget.cornerRadius
import androidx.glance.appwidget.provideContent
import androidx.glance.appwidget.updateAll
import androidx.glance.background
import androidx.glance.layout.Alignment
import androidx.glance.layout.Box
import androidx.glance.layout.Column
import androidx.glance.layout.Row
import androidx.glance.layout.Spacer
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.fillMaxWidth
import androidx.glance.layout.height
import androidx.glance.layout.padding
import androidx.glance.layout.width
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextStyle
import androidx.glance.unit.ColorProvider
import com.voyzer.daycount.MainActivity
import com.voyzer.daycount.R

open class DayCountWidget(
    private val defaultStyle: String = "minimal",
) : GlanceAppWidget() {

    companion object {
        private val TINY = DpSize(60.dp, 60.dp)
        private val STRIP = DpSize(180.dp, 56.dp)
        private val SMALL = DpSize(110.dp, 110.dp)
        private val WIDE = DpSize(250.dp, 110.dp)
        private val LARGE = DpSize(250.dp, 250.dp)

        fun widgetForStyle(style: String): GlanceAppWidget = when (style) {
            "pastel" -> DayCountPastelWidget()
            "bold" -> DayCountBoldWidget()
            "list" -> DayCountListWidget()
            else -> DayCountWidget()
        }

        suspend fun updateAllStyles(context: Context) {
            DayCountWidget().updateAll(context)
            DayCountPastelWidget().updateAll(context)
            DayCountBoldWidget().updateAll(context)
            DayCountListWidget().updateAll(context)
        }
    }

    override val sizeMode: SizeMode =
        SizeMode.Responsive(setOf(TINY, STRIP, SMALL, WIDE, LARGE))

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        val snapshot = WidgetDataStore.readSnapshot(context)
        val appWidgetId = try {
            GlanceAppWidgetManager(context).getAppWidgetId(id)
        } catch (_: Exception) {
            -1
        }
        val config = if (appWidgetId > 0) {
            WidgetDataStore.readConfig(context, appWidgetId, defaultStyle = defaultStyle)
        } else {
            WidgetConfig(eventId = null, style = defaultStyle)
        }

        provideContent {
            GlanceTheme {
                WidgetContent(context, snapshot, config)
            }
        }
    }

    @Composable
    private fun WidgetContent(
        context: Context,
        snapshot: WidgetSnapshot,
        config: WidgetConfig,
    ) {
        val size = LocalSize.current
        val events = snapshot.events
        val isDark = snapshot.themeMode == "dark"

        // Reference UI tokens
        val cardBg = ColorProvider(Color(if (isDark) 0xFF18181A else 0xFFFFFFFF))
        val blackBg = ColorProvider(Color(if (isDark) 0xFFF5F5F7 else 0xFF141316))
        val onBlack = ColorProvider(Color(if (isDark) 0xFF0A0A0A else 0xFFFFFFFF))
        val onBlackMuted = ColorProvider(Color(if (isDark) 0xFF5A5A5F else 0xFFA1A1A6))
        val ink = ColorProvider(Color(if (isDark) 0xFFF5F5F7 else 0xFF0A0A0A))
        val textSecondary = ColorProvider(Color(if (isDark) 0xFF8E8E93 else 0xFF7A7A7C))
        val textTertiary = ColorProvider(Color(if (isDark) 0xFF5A5A5F else 0xFFAEB0B4))
        val hairline = ColorProvider(Color(if (isDark) 0xFF2A2A2D else 0xFFEAEAEC))

        // Pastel always stays light and readable in both themes
        val pastelInk = ColorProvider(Color(0xFF0A0A0A))
        val pastelSecondary = ColorProvider(Color(0xFF5F6368))
        val pastelTertiary = ColorProvider(Color(0xFF7E8289))

        if (events.isEmpty()) {
            val openApp = Intent(context, MainActivity::class.java)
            Column(
                modifier = GlanceModifier
                    .fillMaxSize()
                    .background(cardBg)
                    .cornerRadius(24.dp)
                    .clickable(actionStartActivity(openApp))
                    .padding(16.dp),
                verticalAlignment = Alignment.CenterVertically,
                horizontalAlignment = Alignment.CenterHorizontally,
            ) {
                Text(
                    text = "DayCount",
                    style = TextStyle(color = ink, fontWeight = FontWeight.Bold, fontSize = 15.sp),
                )
                Spacer(modifier = GlanceModifier.height(4.dp))
                Text(
                    text = "Add a date",
                    style = TextStyle(color = textSecondary, fontSize = 12.sp),
                )
            }
            return
        }

        // Resolve the bound event (or fallback to pinned / first)
        val boundEvent = config.eventId?.let { targetId ->
            events.firstOrNull { it.id == targetId }
        }
        val hero = boundEvent ?: events.firstOrNull { it.isPinned } ?: events.first()
        val isToday = hero.signedDaysDelta == 0
        val unitText = if (hero.effectiveMode == "until") "days" else "days since"
        val openHero = openEventIntent(context, hero.id)

        val effectiveStyle = if (size.width >= 250.dp && size.height >= 250.dp && config.style == "minimal") {
            "list"
        } else {
            config.style
        }

        if (effectiveStyle == "list") {
            ListWidget(
                context = context,
                events = events,
                cardBg = cardBg,
                ink = ink,
                textSecondary = textSecondary,
                textTertiary = textTertiary,
                hairline = hairline,
            )
            return
        }

        val customGrad = hero.gradientColors
        val hasCustomGrad = customGrad != null && customGrad.size >= 2
        val isPastel = effectiveStyle == "pastel" && !hasCustomGrad
        val isBold = !hasCustomGrad && (effectiveStyle == "bold" || (!isPastel && isToday))

        val bgModifier = when {
            hasCustomGrad -> {
                val bmp = renderGradientBitmap(
                    colors = customGrad!!,
                    angleDeg = hero.gradientAngle,
                )
                GlanceModifier.background(ImageProvider(bmp))
            }
            isPastel -> GlanceModifier.background(ImageProvider(R.drawable.widget_pastel_bg))
            else -> GlanceModifier.background(if (isBold) blackBg else cardBg)
        }
        val customDark = hasCustomGrad && hero.gradientIsDark
        val primaryInk = when {
            hasCustomGrad -> if (customDark) ColorProvider(Color(0xFFFFFFFF)) else pastelInk
            isPastel -> pastelInk
            isBold -> onBlack
            else -> ink
        }
        val subInk = when {
            hasCustomGrad -> if (customDark) ColorProvider(Color(0xB8FFFFFF)) else pastelSecondary
            isPastel -> pastelSecondary
            isBold -> onBlackMuted
            else -> textSecondary
        }
        val unitInk = when {
            hasCustomGrad -> if (customDark) ColorProvider(Color(0xB8FFFFFF)) else pastelTertiary
            isPastel -> pastelTertiary
            isBold -> onBlackMuted
            else -> textTertiary
        }

        if (effectiveStyle == "compact" || (size.height < 90.dp && size.width >= 150.dp)) {
            Row(
                modifier = GlanceModifier
                    .fillMaxSize()
                    .then(bgModifier)
                    .cornerRadius(22.dp)
                    .clickable(actionStartActivity(openHero))
                    .padding(horizontal = 16.dp, vertical = 10.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Column(modifier = GlanceModifier.defaultWeight()) {
                    Text(
                        text = hero.title,
                        maxLines = 1,
                        style = TextStyle(
                            color = primaryInk,
                            fontWeight = FontWeight.Medium,
                            fontSize = 14.sp,
                        ),
                    )
                    Text(
                        text = if (isToday) "Today" else hero.targetDateIso,
                        maxLines = 1,
                        style = TextStyle(color = subInk, fontSize = 11.sp),
                    )
                }
                Spacer(modifier = GlanceModifier.width(10.dp))
                Row(verticalAlignment = Alignment.Bottom) {
                    Text(
                        text = if (isToday) "0" else hero.primaryText,
                        style = TextStyle(
                            color = primaryInk,
                            fontWeight = FontWeight.Bold,
                            fontSize = 28.sp,
                        ),
                    )
                    Spacer(modifier = GlanceModifier.width(3.dp))
                    Text(
                        text = if (hero.effectiveMode == "until") "d" else "s",
                        style = TextStyle(
                            color = unitInk,
                            fontWeight = FontWeight.Medium,
                            fontSize = 13.sp,
                        ),
                    )
                }
            }
            return
        }

        when {
            size.width >= 250.dp -> {
                Row(
                    modifier = GlanceModifier
                        .fillMaxSize()
                        .then(bgModifier)
                        .cornerRadius(26.dp)
                        .clickable(actionStartActivity(openHero))
                        .padding(20.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Column(modifier = GlanceModifier.defaultWeight()) {
                        Text(
                            text = if (hero.effectiveMode == "until") "Until" else "Since",
                            style = TextStyle(
                                color = subInk,
                                fontWeight = FontWeight.Medium,
                                fontSize = 12.sp,
                            ),
                        )
                        Spacer(modifier = GlanceModifier.height(2.dp))
                        Text(
                            text = hero.title,
                            maxLines = 2,
                            style = TextStyle(
                                color = primaryInk,
                                fontWeight = FontWeight.Bold,
                                fontSize = 18.sp,
                            ),
                        )
                        Spacer(modifier = GlanceModifier.height(4.dp))
                        Text(
                            text = if (isToday) "Today" else hero.targetDateIso,
                            style = TextStyle(color = subInk, fontSize = 12.sp),
                        )
                    }
                    Spacer(modifier = GlanceModifier.width(12.dp))
                    Row(verticalAlignment = Alignment.Bottom) {
                        Text(
                            text = if (isToday) "Today" else hero.primaryText,
                            style = TextStyle(
                                color = primaryInk,
                                fontWeight = FontWeight.Bold,
                                fontSize = if (isToday) 26.sp else 42.sp,
                            ),
                        )
                        if (!isToday) {
                            Spacer(modifier = GlanceModifier.width(4.dp))
                            Text(
                                text = unitText,
                                style = TextStyle(
                                    color = unitInk,
                                    fontWeight = FontWeight.Medium,
                                    fontSize = 13.sp,
                                ),
                            )
                        }
                    }
                }
            }

            size.width >= 110.dp && size.height >= 110.dp -> {
                Column(
                    modifier = GlanceModifier
                        .fillMaxSize()
                        .then(bgModifier)
                        .cornerRadius(24.dp)
                        .clickable(actionStartActivity(openHero))
                        .padding(16.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Text(
                        text = hero.title,
                        maxLines = 2,
                        style = TextStyle(
                            color = primaryInk,
                            fontWeight = FontWeight.Medium,
                            fontSize = 14.sp,
                        ),
                    )
                    Spacer(modifier = GlanceModifier.defaultWeight())
                    Row(verticalAlignment = Alignment.Bottom) {
                        Text(
                            text = if (isToday) "Today" else hero.primaryText,
                            style = TextStyle(
                                color = primaryInk,
                                fontWeight = FontWeight.Bold,
                                fontSize = if (isToday) 22.sp else 36.sp,
                            ),
                        )
                        if (!isToday) {
                            Spacer(modifier = GlanceModifier.width(4.dp))
                            Text(
                                text = if (hero.effectiveMode == "until") "d" else "s",
                                style = TextStyle(
                                    color = unitInk,
                                    fontWeight = FontWeight.Medium,
                                    fontSize = 14.sp,
                                ),
                            )
                        }
                    }
                    Spacer(modifier = GlanceModifier.height(2.dp))
                    Text(
                        text = if (isToday) "Milestone" else unitText,
                        maxLines = 1,
                        style = TextStyle(color = subInk, fontSize = 11.sp),
                    )
                }
            }

            else -> {
                Column(
                    modifier = GlanceModifier
                        .fillMaxSize()
                        .then(bgModifier)
                        .cornerRadius(20.dp)
                        .clickable(actionStartActivity(openHero))
                        .padding(8.dp),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalAlignment = Alignment.CenterHorizontally,
                ) {
                    Text(
                        text = if (isToday) "0" else hero.primaryText,
                        style = TextStyle(
                            color = primaryInk,
                            fontWeight = FontWeight.Bold,
                            fontSize = 26.sp,
                        ),
                    )
                    Text(
                        text = if (hero.effectiveMode == "until") "d" else "since",
                        style = TextStyle(color = unitInk, fontSize = 10.sp),
                    )
                }
            }
        }
    }

    @Composable
    private fun ListWidget(
        context: Context,
        events: List<WidgetEventItem>,
        cardBg: ColorProvider,
        ink: ColorProvider,
        textSecondary: ColorProvider,
        textTertiary: ColorProvider,
        hairline: ColorProvider,
    ) {
        val list = events.take(6)
        Column(
            modifier = GlanceModifier
                .fillMaxSize()
                .background(cardBg)
                .cornerRadius(26.dp)
                .padding(18.dp),
        ) {
            Text(
                text = "DayCount",
                style = TextStyle(
                    color = textSecondary,
                    fontWeight = FontWeight.Medium,
                    fontSize = 12.sp,
                ),
            )
            Spacer(modifier = GlanceModifier.height(8.dp))
            list.forEachIndexed { idx, ev ->
                if (idx > 0) {
                    Box(
                        modifier = GlanceModifier
                            .fillMaxWidth()
                            .height(1.dp)
                            .background(hairline),
                    ) {}
                }
                Row(
                    modifier = GlanceModifier
                        .fillMaxWidth()
                        .clickable(actionStartActivity(openEventIntent(context, ev.id)))
                        .padding(vertical = 7.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Text(
                        text = ev.title,
                        maxLines = 1,
                        modifier = GlanceModifier.defaultWeight(),
                        style = TextStyle(
                            color = ink,
                            fontWeight = FontWeight.Medium,
                            fontSize = 14.sp,
                        ),
                    )
                    Spacer(modifier = GlanceModifier.width(8.dp))
                    Text(
                        text = if (ev.signedDaysDelta == 0) "Today" else ev.primaryText,
                        style = TextStyle(
                            color = ink,
                            fontWeight = FontWeight.Bold,
                            fontSize = 18.sp,
                        ),
                    )
                    if (ev.signedDaysDelta != 0) {
                        Spacer(modifier = GlanceModifier.width(3.dp))
                        Text(
                            text = if (ev.effectiveMode == "until") "d" else "s",
                            style = TextStyle(color = textTertiary, fontSize = 11.sp),
                        )
                    }
                }
            }
        }
    }

    private fun renderGradientBitmap(
        colors: IntArray,
        angleDeg: Float,
        width: Int = 360,
        height: Int = 360,
    ): Bitmap {
        val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val rad = Math.toRadians(angleDeg.toDouble())
        val dx = cos(rad).toFloat()
        val dy = sin(rad).toFloat()
        val cx = width / 2f
        val cy = height / 2f
        val halfSpan = (width + height) / 4f
        val shader = LinearGradient(
            cx - dx * halfSpan,
            cy - dy * halfSpan,
            cx + dx * halfSpan,
            cy + dy * halfSpan,
            colors,
            null,
            Shader.TileMode.CLAMP,
        )
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply { this.shader = shader }
        canvas.drawRect(0f, 0f, width.toFloat(), height.toFloat(), paint)
        return bitmap
    }

    private fun openEventIntent(context: Context, eventId: String): Intent {
        return Intent(Intent.ACTION_VIEW, Uri.parse("daycount://event/$eventId")).apply {
            setClass(context, MainActivity::class.java)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
    }
}

class DayCountPastelWidget : DayCountWidget(defaultStyle = "pastel")
class DayCountBoldWidget : DayCountWidget(defaultStyle = "bold")
class DayCountListWidget : DayCountWidget(defaultStyle = "list")
