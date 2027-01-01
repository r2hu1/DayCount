package com.voyzer.daycount.widgets

import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.net.Uri
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.DpSize
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.GlanceTheme
import androidx.glance.Image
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
import androidx.glance.layout.ContentScale
import androidx.glance.layout.Row
import androidx.glance.layout.Spacer
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.fillMaxWidth
import androidx.glance.layout.height
import androidx.glance.layout.padding
import androidx.glance.layout.size
import androidx.glance.layout.width
import androidx.glance.text.FontFamily
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextStyle
import androidx.glance.unit.ColorProvider
import com.voyzer.daycount.MainActivity
import com.voyzer.daycount.R
import java.text.NumberFormat
import java.time.LocalDate
import java.time.format.DateTimeFormatter
import java.util.Locale

open class DayCountWidget(
    private val defaultStyle: String = "minimal",
) : GlanceAppWidget() {

    companion object {
        private val SMALL = DpSize(110.dp, 110.dp)
        private val WIDE = DpSize(240.dp, 110.dp)
        private val LIST = DpSize(240.dp, 220.dp)

        // Reference palette constants
        private const val HEX_CANVAS_LIGHT = 0xFFF5F4F7.toInt()
        private const val HEX_CARD_LIGHT = 0xFFFFFFFF.toInt()
        private const val HEX_CARD_DARK = 0xFF18181A.toInt()
        private const val HEX_INK_LIGHT = 0xFF141316.toInt()
        private const val HEX_INK_DARK = 0xFFF5F5F7.toInt()
        private const val HEX_SEC_LIGHT = 0xFF7A7A7C.toInt()
        private const val HEX_SEC_DARK = 0xFF8E8E93.toInt()
        private const val HEX_FADED_LIGHT = 0xFFAEB0B4.toInt()
        private const val HEX_FADED_DARK = 0xFF5A5A5F.toInt()
        private const val HEX_DIV_LIGHT = 0xFFEEEDF1.toInt()
        private const val HEX_DIV_DARK = 0xFF2A2A2D.toInt()

        private const val HEX_MINT = 0xFFC3E9DE.toInt()
        private const val HEX_LAVENDER = 0xFFD3DFF9.toInt()
        private const val HEX_YELLOW = 0xFFF2EDBC.toInt()
        private const val HEX_BLUSH = 0xFFF6D5D0.toInt()
        private const val HEX_LILAC = 0xFFE3D7F7.toInt()
        private const val HEX_SAGE = 0xFFD9ECD2.toInt()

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

    override val sizeMode: SizeMode = SizeMode.Responsive(setOf(SMALL, WIDE, LIST))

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
            WidgetConfig(eventId = null, style = defaultStyle, accent = "auto")
        }

        val isSystemDark =
            (context.resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK) ==
                Configuration.UI_MODE_NIGHT_YES

        provideContent {
            GlanceTheme {
                WidgetContent(context, snapshot, config, isSystemDark)
            }
        }
    }

    private data class DisplayCount(
        val numeral: String,
        val unit: String,
        val caption: String,
        val tag: String,
        val isUntil: Boolean,
    )

    private fun buildDisplayCount(ev: WidgetEventItem): DisplayCount {
        val isUntilMode = ev.mode == "until" || (ev.mode != "since" && ev.effectiveMode == "until")
        val isPassedUntil = ev.mode == "until" && ev.signedDaysDelta < 0
        val isToday = ev.signedDaysDelta == 0
        val tag = if (isUntilMode) "Until" else "Since"

        val locale = Locale.getDefault()
        val parsedDate = try {
            LocalDate.parse(if (ev.resolvedDateIso.isNotEmpty()) ev.resolvedDateIso else ev.targetDateIso)
        } catch (_: Exception) {
            null
        }
        val untilFmt = DateTimeFormatter.ofPattern("EEE, d MMM", locale)
        val sinceFmt = DateTimeFormatter.ofPattern("d MMM yyyy", locale)
        val dateText = if (parsedDate != null) {
            if (isUntilMode) "until ${parsedDate.format(untilFmt)}"
            else "since ${parsedDate.format(sinceFmt)}"
        } else {
            if (isUntilMode) "until ${ev.targetDateIso}" else "since ${ev.targetDateIso}"
        }

        if (isToday) {
            return DisplayCount(
                numeral = "Today",
                unit = "",
                caption = if (isUntilMode) "happening today" else "started today",
                tag = tag,
                isUntil = isUntilMode,
            )
        }

        if (isPassedUntil) {
            val ago = ev.absDays
            val agoFormatted = NumberFormat.getIntegerInstance(locale).format(ago)
            val agoUnit = if (ago == 1) "day ago" else "days ago"
            return DisplayCount(
                numeral = "Done",
                unit = "",
                caption = "$agoFormatted $agoUnit",
                tag = "Until",
                isUntil = true,
            )
        }

        val abs = ev.absDays
        if (abs > 9999) {
            val years = abs / 365
            val months = (abs % 365) / 30
            return DisplayCount(
                numeral = "${years}y ${months}m",
                unit = "",
                caption = dateText,
                tag = tag,
                isUntil = isUntilMode,
            )
        }

        val numStr = NumberFormat.getIntegerInstance(locale).format(abs)
        val unitStr = if (abs == 1) "day" else "days"
        return DisplayCount(
            numeral = numStr,
            unit = unitStr,
            caption = dateText,
            tag = tag,
            isUntil = isUntilMode,
        )
    }

    private fun resolveAccentColor(accentKey: String, isUntil: Boolean, colorKey: String): Int {
        return when (accentKey.lowercase()) {
            "mint" -> HEX_MINT
            "lavender" -> HEX_LAVENDER
            "yellow" -> HEX_YELLOW
            "mono" -> HEX_DIV_LIGHT
            else -> when (colorKey.lowercase()) {
                "mint", "emerald", "teal" -> HEX_MINT
                "lavender", "indigo", "ocean", "sky" -> HEX_LAVENDER
                "yellow", "amber" -> HEX_YELLOW
                "blush", "rose", "coral", "terracotta" -> HEX_BLUSH
                "lilac", "violet" -> HEX_LILAC
                "sage" -> HEX_SAGE
                else -> if (isUntil) HEX_LAVENDER else HEX_MINT
            }
        }
    }

    @Composable
    private fun WidgetContent(
        context: Context,
        snapshot: WidgetSnapshot,
        config: WidgetConfig,
        isSystemDark: Boolean,
    ) {
        val size = LocalSize.current
        val events = snapshot.events
        val isDark = isSystemDark

        val cardBgInt = if (isDark) HEX_CARD_DARK else HEX_CARD_LIGHT
        val cardBg = ColorProvider(Color(cardBgInt))
        val inkInt = if (isDark) HEX_INK_DARK else HEX_INK_LIGHT
        val secInt = if (isDark) HEX_SEC_DARK else HEX_SEC_LIGHT
        val fadedInt = if (isDark) HEX_FADED_DARK else HEX_FADED_LIGHT
        val divInt = if (isDark) HEX_DIV_DARK else HEX_DIV_LIGHT

        val ink = ColorProvider(Color(inkInt))
        val sec = ColorProvider(Color(secInt))
        val div = ColorProvider(Color(divInt))

        if (events.isEmpty()) {
            val openApp = Intent(context, MainActivity::class.java)
            Column(
                modifier = GlanceModifier
                    .fillMaxSize()
                    .background(cardBg)
                    .cornerRadius(R.dimen.widget_corner_radius)
                    .clickable(actionStartActivity(openApp))
                    .padding(16.dp),
                verticalAlignment = Alignment.CenterVertically,
                horizontalAlignment = Alignment.CenterHorizontally,
            ) {
                Text(
                    text = "DayCount",
                    style = TextStyle(
                        color = ink,
                        fontFamily = FontFamily.SansSerif,
                        fontWeight = FontWeight.Medium,
                        fontSize = 15.sp,
                    ),
                )
                Spacer(modifier = GlanceModifier.height(4.dp))
                Text(
                    text = "Tap to add a date",
                    style = TextStyle(
                        color = sec,
                        fontFamily = FontFamily.SansSerif,
                        fontWeight = FontWeight.Normal,
                        fontSize = 12.sp,
                    ),
                )
            }
            return
        }

        val isListMode = config.style == "list" || (size.width >= 240.dp && size.height >= 210.dp && config.style != "bold" && config.style != "pastel")
        if (isListMode && config.style == "list" || (size.width >= 240.dp && size.height >= 220.dp && config.eventId == null)) {
            ListWidget(context, events, isDark, cardBg, inkInt, secInt, fadedInt, divInt, config.accent)
            return
        }

        val bound = config.eventId?.let { targetId -> events.firstOrNull { it.id == targetId } }
        val hero = bound ?: events.firstOrNull { it.isPinned } ?: events.first()
        val display = buildDisplayCount(hero)
        val accentInt = resolveAccentColor(config.accent, display.isUntil, hero.colorKey)
        val openHero = openEventIntent(context, hero.id)

        val isBold = config.style == "bold"
        val isPastel = config.style == "pastel"

        val primaryTextInt = if (isBold) HEX_INK_LIGHT else inkInt
        val secondaryTextInt = if (isBold) 0xFF4A4F52.toInt() else secInt
        val unitTextInt = if (isBold) 0xFF4A4F52.toInt() else fadedInt
        val tagBgInt = if (isBold) 0x26141316 else if (isDark) 0xFF2A2A2D.toInt() else HEX_CANVAS_LIGHT
        val tagTextInt = if (isBold) HEX_INK_LIGHT else secInt
        val chipBgInt = if (isBold) 0xBFFFFFFF.toInt() else accentInt
        val chipFgInt = HEX_INK_LIGHT

        val bgModifier = when {
            isBold -> GlanceModifier.background(ColorProvider(Color(accentInt)))
            isPastel -> GlanceModifier.background(
                ImageProvider(
                    WidgetBitmapRenderer.renderCornerBlobBackground(
                        context = context,
                        baseColor = cardBgInt,
                        blobColor = accentInt,
                        isDark = isDark,
                    ),
                ),
            )
            else -> GlanceModifier.background(cardBg)
        }

        val primaryInk = ColorProvider(Color(primaryTextInt))
        val secondaryInk = ColorProvider(Color(secondaryTextInt))
        val tagInk = ColorProvider(Color(tagTextInt))
        val tagBg = ColorProvider(Color(tagBgInt))

        val isWide = size.width >= 220.dp && size.height < 210.dp

        if (isWide) {
            val chipBmp = WidgetBitmapRenderer.renderIconChip(
                context = context,
                iconKey = hero.icon,
                bgColor = chipBgInt,
                fgColor = chipFgInt,
                sizeDp = 36f,
            )
            val countBmp = WidgetBitmapRenderer.renderCountBitmap(
                context = context,
                numeral = display.numeral,
                unit = display.unit,
                numeralSp = if (display.numeral.length > 5) 34f else 42f,
                textColor = primaryTextInt,
                unitColor = unitTextInt,
                alignRight = true,
                maxWidthDp = 128f,
            )
            val showProgress = display.isUntil && hero.progress != null && hero.signedDaysDelta > 0

            Column(
                modifier = GlanceModifier
                    .fillMaxSize()
                    .then(bgModifier)
                    .cornerRadius(R.dimen.widget_corner_radius)
                    .clickable(actionStartActivity(openHero))
                    .padding(16.dp),
            ) {
                Row(
                    modifier = GlanceModifier.fillMaxWidth().defaultWeight(),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Column(
                        modifier = GlanceModifier.defaultWeight(),
                        verticalAlignment = Alignment.CenterVertically,
                    ) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Image(
                                provider = ImageProvider(chipBmp),
                                contentDescription = hero.title,
                                modifier = GlanceModifier.size(36.dp),
                            )
                            Spacer(modifier = GlanceModifier.width(8.dp))
                            Box(
                                modifier = GlanceModifier
                                    .background(tagBg)
                                    .cornerRadius(10.dp)
                                    .padding(horizontal = 8.dp, vertical = 3.dp),
                            ) {
                                Text(
                                    text = display.tag,
                                    style = TextStyle(
                                        color = tagInk,
                                        fontFamily = FontFamily.SansSerif,
                                        fontWeight = FontWeight.Medium,
                                        fontSize = 11.sp,
                                    ),
                                )
                            }
                        }
                        Spacer(modifier = GlanceModifier.height(8.dp))
                        Text(
                            text = hero.title,
                            maxLines = 1,
                            style = TextStyle(
                                color = primaryInk,
                                fontFamily = FontFamily.SansSerif,
                                fontWeight = FontWeight.Medium,
                                fontSize = 15.sp,
                            ),
                        )
                        Spacer(modifier = GlanceModifier.height(2.dp))
                        Text(
                            text = display.caption,
                            maxLines = 1,
                            style = TextStyle(
                                color = secondaryInk,
                                fontFamily = FontFamily.SansSerif,
                                fontWeight = FontWeight.Normal,
                                fontSize = 12.sp,
                            ),
                        )
                    }
                    Spacer(modifier = GlanceModifier.width(10.dp))
                    Image(
                        provider = ImageProvider(countBmp),
                        contentDescription = "${display.numeral} ${display.unit}",
                        contentScale = ContentScale.Fit,
                    )
                }

                if (showProgress) {
                    Spacer(modifier = GlanceModifier.height(10.dp))
                    val progBmp = WidgetBitmapRenderer.renderProgressBar(
                        context = context,
                        progress = hero.progress!!,
                        fillColor = if (isBold) HEX_INK_LIGHT else accentInt,
                        trackColor = if (isBold) 0x26141316 else divInt,
                    )
                    Image(
                        provider = ImageProvider(progBmp),
                        contentDescription = "Progress",
                        modifier = GlanceModifier.fillMaxWidth().height(4.dp),
                        contentScale = ContentScale.FillBounds,
                    )
                }
            }
        } else {
            // Small (2×2) layout: top row chip + tag, title below, spacer, numeral + caption pinned bottom.
            val chipBmp = WidgetBitmapRenderer.renderIconChip(
                context = context,
                iconKey = hero.icon,
                bgColor = chipBgInt,
                fgColor = chipFgInt,
                sizeDp = 36f,
            )
            val countBmp = WidgetBitmapRenderer.renderCountBitmap(
                context = context,
                numeral = display.numeral,
                unit = display.unit,
                numeralSp = if (display.numeral.length > 5) 28f else 34f,
                textColor = primaryTextInt,
                unitColor = unitTextInt,
                alignRight = false,
                maxWidthDp = 124f,
            )

            Column(
                modifier = GlanceModifier
                    .fillMaxSize()
                    .then(bgModifier)
                    .cornerRadius(R.dimen.widget_corner_radius)
                    .clickable(actionStartActivity(openHero))
                    .padding(16.dp),
            ) {
                Row(
                    modifier = GlanceModifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Image(
                        provider = ImageProvider(chipBmp),
                        contentDescription = hero.title,
                        modifier = GlanceModifier.size(36.dp),
                    )
                    Spacer(modifier = GlanceModifier.defaultWeight())
                    Box(
                        modifier = GlanceModifier
                            .background(tagBg)
                            .cornerRadius(10.dp)
                            .padding(horizontal = 8.dp, vertical = 3.dp),
                    ) {
                        Text(
                            text = display.tag,
                            style = TextStyle(
                                color = tagInk,
                                fontFamily = FontFamily.SansSerif,
                                fontWeight = FontWeight.Medium,
                                fontSize = 11.sp,
                            ),
                        )
                    }
                }
                Spacer(modifier = GlanceModifier.height(8.dp))
                Text(
                    text = hero.title,
                    maxLines = 2,
                    style = TextStyle(
                        color = primaryInk,
                        fontFamily = FontFamily.SansSerif,
                        fontWeight = FontWeight.Medium,
                        fontSize = 14.sp,
                    ),
                )
                Spacer(modifier = GlanceModifier.defaultWeight())
                Image(
                    provider = ImageProvider(countBmp),
                    contentDescription = "${display.numeral} ${display.unit}",
                    contentScale = ContentScale.Fit,
                )
                Spacer(modifier = GlanceModifier.height(2.dp))
                Text(
                    text = display.caption,
                    maxLines = 1,
                    style = TextStyle(
                        color = secondaryInk,
                        fontFamily = FontFamily.SansSerif,
                        fontWeight = FontWeight.Normal,
                        fontSize = 11.sp,
                    ),
                )
            }
        }
    }

    @Composable
    private fun ListWidget(
        context: Context,
        events: List<WidgetEventItem>,
        isDark: Boolean,
        cardBg: ColorProvider,
        inkInt: Int,
        secInt: Int,
        fadedInt: Int,
        divInt: Int,
        accentKey: String,
    ) {
        val ink = ColorProvider(Color(inkInt))
        val sec = ColorProvider(Color(secInt))
        val div = ColorProvider(Color(divInt))
        val nearest = events.sortedBy { it.absDays }.take(4)

        Column(
            modifier = GlanceModifier
                .fillMaxSize()
                .background(cardBg)
                .cornerRadius(R.dimen.widget_corner_radius)
                .padding(16.dp),
        ) {
            Text(
                text = "DayCount",
                style = TextStyle(
                    color = sec,
                    fontFamily = FontFamily.SansSerif,
                    fontWeight = FontWeight.Medium,
                    fontSize = 12.sp,
                ),
            )
            Spacer(modifier = GlanceModifier.height(8.dp))
            nearest.forEachIndexed { idx, ev ->
                if (idx > 0) {
                    Box(
                        modifier = GlanceModifier
                            .fillMaxWidth()
                            .height(1.dp)
                            .background(div),
                    ) {}
                }
                val display = buildDisplayCount(ev)
                val accentInt = resolveAccentColor(accentKey, display.isUntil, ev.colorKey)
                val chipBmp = WidgetBitmapRenderer.renderIconChip(
                    context = context,
                    iconKey = ev.icon,
                    bgColor = accentInt,
                    fgColor = HEX_INK_LIGHT,
                    sizeDp = 30f,
                )
                val countBmp = WidgetBitmapRenderer.renderCountBitmap(
                    context = context,
                    numeral = display.numeral,
                    unit = if (display.unit.isNotEmpty()) display.unit.take(1) else "",
                    numeralSp = if (display.numeral.length > 5) 16f else 20f,
                    textColor = inkInt,
                    unitColor = fadedInt,
                    alignRight = true,
                    maxWidthDp = 76f,
                )
                Row(
                    modifier = GlanceModifier
                        .fillMaxWidth()
                        .clickable(actionStartActivity(openEventIntent(context, ev.id)))
                        .padding(vertical = 8.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Image(
                        provider = ImageProvider(chipBmp),
                        contentDescription = ev.title,
                        modifier = GlanceModifier.size(30.dp),
                    )
                    Spacer(modifier = GlanceModifier.width(10.dp))
                    Column(modifier = GlanceModifier.defaultWeight()) {
                        Text(
                            text = ev.title,
                            maxLines = 1,
                            style = TextStyle(
                                color = ink,
                                fontFamily = FontFamily.SansSerif,
                                fontWeight = FontWeight.Medium,
                                fontSize = 14.sp,
                            ),
                        )
                        Text(
                            text = display.caption,
                            maxLines = 1,
                            style = TextStyle(
                                color = sec,
                                fontFamily = FontFamily.SansSerif,
                                fontWeight = FontWeight.Normal,
                                fontSize = 11.sp,
                            ),
                        )
                    }
                    Spacer(modifier = GlanceModifier.width(8.dp))
                    Image(
                        provider = ImageProvider(countBmp),
                        contentDescription = "${display.numeral} ${display.unit}",
                        contentScale = ContentScale.Fit,
                    )
                }
            }
        }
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
