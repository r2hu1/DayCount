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

        // Tear-off Paper (light) & Ink (dark) tokens
        val bg = ColorProvider(Color(if (isDark) 0xFF161513 else 0xFFF6F2EA))
        val ink = ColorProvider(Color(if (isDark) 0xFFF1ECE2 else 0xFF1B1916))
        val inkSecondary = ColorProvider(Color(if (isDark) 0xFFB3AB9E else 0xFF5C564C))
        val hairline = ColorProvider(Color(if (isDark) 0xFF34302A else 0xFFDDD6C8))
        val untilTone = ColorProvider(Color(if (isDark) 0xFF9DB6DE else 0xFF2B4C7E))
        val sinceTone = ColorProvider(Color(if (isDark) 0xFF8DBFAE else 0xFF2F5D50))
        val accent = ColorProvider(Color(if (isDark) 0xFFF0704F else 0xFFC8412B))

        if (events.isEmpty()) {
            val openApp = Intent(context, MainActivity::class.java)
            Column(
                modifier = GlanceModifier
                    .fillMaxSize()
                    .background(bg)
                    .cornerRadius(28.dp)
                    .clickable(actionStartActivity(openApp))
                    .padding(16.dp),
                verticalAlignment = Alignment.CenterVertically,
                horizontalAlignment = Alignment.CenterHorizontally,
            ) {
                Text(
                    text = "DayCount",
                    style = TextStyle(color = ink, fontWeight = FontWeight.Bold, fontSize = 16.sp),
                )
                Spacer(modifier = GlanceModifier.height(4.dp))
                Text(
                    text = "Tap to add a date",
                    style = TextStyle(color = inkSecondary, fontSize = 12.sp),
                )
            }
            return
        }

        val hero = events.firstOrNull { it.isPinned } ?: events.first()
        val heroTone = when {
            hero.signedDaysDelta == 0 && hero.effectiveMode == "until" -> accent
            hero.effectiveMode == "since" -> sinceTone
            else -> untilTone
        }
        val openHero = openEventIntent(context, hero.id)

        when {
            size.width >= 250.dp && size.height >= 250.dp -> {
                // Large (4x4) Tear-off ledger list
                val list = events.take(6)
                Column(
                    modifier = GlanceModifier
                        .fillMaxSize()
                        .background(bg)
                        .cornerRadius(28.dp)
                        .padding(18.dp),
                ) {
                    Text(
                        text = "DAYCOUNT",
                        style = TextStyle(
                            color = inkSecondary,
                            fontWeight = FontWeight.Bold,
                            fontSize = 11.sp,
                        ),
                    )
                    Spacer(modifier = GlanceModifier.height(8.dp))
                    Spacer(modifier = GlanceModifier.fillMaxWidth().height(1.dp).background(hairline))
                    list.forEach { ev ->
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
                                    fontSize = 14.sp,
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
                        Spacer(modifier = GlanceModifier.fillMaxWidth().height(1.dp).background(hairline))
                    }
                }
            }

            size.width >= 250.dp -> {
                // Wide (4x2) Tear-off hero
                Row(
                    modifier = GlanceModifier
                        .fillMaxSize()
                        .background(bg)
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
                                color = ink,
                                fontWeight = FontWeight.Bold,
                                fontSize = 17.sp,
                            ),
                        )
                        Spacer(modifier = GlanceModifier.height(4.dp))
                        Text(
                            text = hero.targetDateIso,
                            style = TextStyle(
                                color = inkSecondary,
                                fontSize = 12.sp,
                            ),
                        )
                    }
                    Spacer(modifier = GlanceModifier.width(12.dp))
                    Column(horizontalAlignment = Alignment.End) {
                        Text(
                            text = if (hero.signedDaysDelta == 0) "Today" else hero.primaryText,
                            style = TextStyle(
                                color = ink,
                                fontWeight = FontWeight.Bold,
                                fontSize = if (hero.signedDaysDelta == 0) 28.sp else 40.sp,
                            ),
                        )
                        Text(
                            text = hero.unitLabel,
                            style = TextStyle(
                                color = heroTone,
                                fontWeight = FontWeight.Bold,
                                fontSize = 10.sp,
                            ),
                        )
                    }
                }
            }

            size.width >= 110.dp && size.height >= 110.dp -> {
                // Small (2x2)
                Column(
                    modifier = GlanceModifier
                        .fillMaxSize()
                        .background(bg)
                        .cornerRadius(24.dp)
                        .clickable(actionStartActivity(openHero))
                        .padding(16.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Text(
                        text = hero.title,
                        maxLines = 2,
                        style = TextStyle(
                            color = ink,
                            fontWeight = FontWeight.Medium,
                            fontSize = 13.sp,
                        ),
                    )
                    Spacer(modifier = GlanceModifier.height(8.dp))
                    Text(
                        text = if (hero.signedDaysDelta == 0) "Today" else hero.primaryText,
                        style = TextStyle(
                            color = ink,
                            fontWeight = FontWeight.Bold,
                            fontSize = if (hero.signedDaysDelta == 0) 26.sp else 36.sp,
                        ),
                    )
                    Text(
                        text = hero.unitLabel,
                        style = TextStyle(
                            color = heroTone,
                            fontWeight = FontWeight.Bold,
                            fontSize = 10.sp,
                        ),
                    )
                }
            }

            else -> {
                // Tiny (1x1)
                Column(
                    modifier = GlanceModifier
                        .fillMaxSize()
                        .background(bg)
                        .cornerRadius(20.dp)
                        .clickable(actionStartActivity(openHero))
                        .padding(8.dp),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalAlignment = Alignment.CenterHorizontally,
                ) {
                    Text(
                        text = if (hero.signedDaysDelta == 0) "0" else hero.primaryText,
                        style = TextStyle(
                            color = ink,
                            fontWeight = FontWeight.Bold,
                            fontSize = 26.sp,
                        ),
                    )
                    Text(
                        text = hero.unitLabel.split(" ").firstOrNull() ?: "DAYS",
                        style = TextStyle(
                            color = heroTone,
                            fontWeight = FontWeight.Bold,
                            fontSize = 8.sp,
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
