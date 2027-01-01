package com.voyzer.daycount.widgets

import android.content.Context
import android.content.Intent
import android.net.Uri
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.DpSize
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.GlanceTheme
import androidx.glance.LocalSize
import androidx.glance.action.clickable
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.SizeMode
import androidx.glance.appwidget.action.actionStartActivity
import androidx.glance.appwidget.cornerRadius
import androidx.glance.appwidget.provideContent
import androidx.glance.background
import androidx.glance.layout.Alignment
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

class DayCountWidget : GlanceAppWidget() {

    companion object {
        private val TINY = DpSize(60.dp, 60.dp)
        private val SMALL = DpSize(110.dp, 110.dp)
        private val WIDE = DpSize(250.dp, 110.dp)
        private val LARGE = DpSize(250.dp, 250.dp)
    }

    override val sizeMode: SizeMode = SizeMode.Responsive(setOf(TINY, SMALL, WIDE, LARGE))

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        val snapshot = WidgetDataStore.readSnapshot(context)
        provideContent {
            GlanceTheme {
                WidgetContent(context, snapshot)
            }
        }
    }

    @Composable
    private fun WidgetContent(context: Context, snapshot: WidgetSnapshot) {
        val size = LocalSize.current
        val events = snapshot.events
        val isDark = snapshot.themeMode == "dark"

        // Reference UI tokens
        val cardBg = ColorProvider(Color(if (isDark) 0xFF1A1A1D else 0xFFFFFFFF))
        val blackBg = ColorProvider(Color(if (isDark) 0xFFF5F4F7 else 0xFF141316))
        val onBlack = ColorProvider(Color(if (isDark) 0xFF0E0E10 else 0xFFFFFFFF))
        val ink = ColorProvider(Color(if (isDark) 0xFFF5F4F7 else 0xFF0A0A0B))
        val textSecondary = ColorProvider(Color(if (isDark) 0xFFA1A1A6 else 0xFF7A7A7C))
        val textTertiary = ColorProvider(Color(if (isDark) 0xFF6E6E73 else 0xFFAEB0B4))
        val hairline = ColorProvider(Color(if (isDark) 0xFF26262A else 0xFFECEBEF))

        if (events.isEmpty()) {
            val openApp = Intent(context, MainActivity::class.java)
            Column(
                modifier = GlanceModifier
                    .fillMaxSize()
                    .background(cardBg)
                    .cornerRadius(28.dp)
                    .clickable(actionStartActivity(openApp))
                    .padding(18.dp),
                verticalAlignment = Alignment.CenterVertically,
                horizontalAlignment = Alignment.CenterHorizontally,
            ) {
                Text(
                    text = "DayCount",
                    style = TextStyle(color = ink, fontWeight = FontWeight.Bold, fontSize = 16.sp),
                )
                Spacer(modifier = GlanceModifier.height(4.dp))
                Text(
                    text = "Add a date",
                    style = TextStyle(color = textSecondary, fontSize = 12.sp),
                )
            }
            return
        }

        val hero = events.firstOrNull { it.isPinned } ?: events.first()
        val isToday = hero.signedDaysDelta == 0
        val unitText = if (hero.effectiveMode == "until") "days" else "days since"
        val openHero = openEventIntent(context, hero.id)

        when {
            size.width >= 250.dp && size.height >= 250.dp -> {
                val list = events.take(6)
                Column(
                    modifier = GlanceModifier
                        .fillMaxSize()
                        .background(cardBg)
                        .cornerRadius(28.dp)
                        .padding(20.dp),
                ) {
                    Text(
                        text = "DayCount",
                        style = TextStyle(
                            color = textSecondary,
                            fontWeight = FontWeight.Medium,
                            fontSize = 13.sp,
                        ),
                    )
                    Spacer(modifier = GlanceModifier.height(10.dp))
                    list.forEachIndexed { idx, ev ->
                        if (idx > 0) {
                            Spacer(modifier = GlanceModifier.fillMaxWidth().height(1.dp).background(hairline))
                        }
                        Row(
                            modifier = GlanceModifier
                                .fillMaxWidth()
                                .clickable(actionStartActivity(openEventIntent(context, ev.id)))
                                .padding(vertical = 8.dp),
                            verticalAlignment = Alignment.CenterVertically,
                        ) {
                            Text(
                                text = ev.title,
                                maxLines = 1,
                                modifier = GlanceModifier.defaultWeight(),
                                style = TextStyle(
                                    color = ink,
                                    fontWeight = FontWeight.Medium,
                                    fontSize = 15.sp,
                                ),
                            )
                            Spacer(modifier = GlanceModifier.width(8.dp))
                            Text(
                                text = if (ev.signedDaysDelta == 0) "Today" else ev.primaryText,
                                style = TextStyle(
                                    color = ink,
                                    fontWeight = FontWeight.Bold,
                                    fontSize = 20.sp,
                                ),
                            )
                        }
                    }
                }
            }

            size.width >= 250.dp -> {
                val tileBg = if (isToday) blackBg else cardBg
                val tileInk = if (isToday) onBlack else ink
                val tileSub = if (isToday) onBlack else textSecondary
                val tileUnit = if (isToday) onBlack else textTertiary

                Row(
                    modifier = GlanceModifier
                        .fillMaxSize()
                        .background(tileBg)
                        .cornerRadius(28.dp)
                        .clickable(actionStartActivity(openHero))
                        .padding(20.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Column(modifier = GlanceModifier.defaultWeight()) {
                        Text(
                            text = hero.title,
                            maxLines = 2,
                            style = TextStyle(
                                color = tileInk,
                                fontWeight = FontWeight.Medium,
                                fontSize = 17.sp,
                            ),
                        )
                        Spacer(modifier = GlanceModifier.height(4.dp))
                        Text(
                            text = hero.targetDateIso,
                            style = TextStyle(color = tileSub, fontSize = 12.sp),
                        )
                    }
                    Spacer(modifier = GlanceModifier.width(12.dp))
                    Row(verticalAlignment = Alignment.Bottom) {
                        Text(
                            text = if (isToday) "Today" else hero.primaryText,
                            style = TextStyle(
                                color = tileInk,
                                fontWeight = FontWeight.Bold,
                                fontSize = if (isToday) 26.sp else 40.sp,
                            ),
                        )
                        if (!isToday) {
                            Spacer(modifier = GlanceModifier.width(4.dp))
                            Text(
                                text = unitText,
                                style = TextStyle(
                                    color = tileUnit,
                                    fontWeight = FontWeight.Medium,
                                    fontSize = 14.sp,
                                ),
                            )
                        }
                    }
                }
            }

            size.width >= 110.dp && size.height >= 110.dp -> {
                val tileBg = if (isToday) blackBg else cardBg
                val tileInk = if (isToday) onBlack else ink
                val tileUnit = if (isToday) onBlack else textTertiary

                Column(
                    modifier = GlanceModifier
                        .fillMaxSize()
                        .background(tileBg)
                        .cornerRadius(24.dp)
                        .clickable(actionStartActivity(openHero))
                        .padding(16.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Text(
                        text = hero.title,
                        maxLines = 2,
                        style = TextStyle(
                            color = tileInk,
                            fontWeight = FontWeight.Medium,
                            fontSize = 14.sp,
                        ),
                    )
                    Spacer(modifier = GlanceModifier.height(10.dp))
                    Row(verticalAlignment = Alignment.Bottom) {
                        Text(
                            text = if (isToday) "Today" else hero.primaryText,
                            style = TextStyle(
                                color = tileInk,
                                fontWeight = FontWeight.Bold,
                                fontSize = if (isToday) 24.sp else 36.sp,
                            ),
                        )
                        if (!isToday) {
                            Spacer(modifier = GlanceModifier.width(4.dp))
                            Text(
                                text = if (hero.effectiveMode == "until") "d" else "s",
                                style = TextStyle(
                                    color = tileUnit,
                                    fontWeight = FontWeight.Medium,
                                    fontSize = 14.sp,
                                ),
                            )
                        }
                    }
                }
            }

            else -> {
                Column(
                    modifier = GlanceModifier
                        .fillMaxSize()
                        .background(if (isToday) blackBg else cardBg)
                        .cornerRadius(20.dp)
                        .clickable(actionStartActivity(openHero))
                        .padding(8.dp),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalAlignment = Alignment.CenterHorizontally,
                ) {
                    Text(
                        text = if (isToday) "0" else hero.primaryText,
                        style = TextStyle(
                            color = if (isToday) onBlack else ink,
                            fontWeight = FontWeight.Bold,
                            fontSize = 26.sp,
                        ),
                    )
                    Text(
                        text = if (hero.effectiveMode == "until") "d" else "since",
                        style = TextStyle(
                            color = if (isToday) onBlack else textTertiary,
                            fontSize = 10.sp,
                        ),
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
