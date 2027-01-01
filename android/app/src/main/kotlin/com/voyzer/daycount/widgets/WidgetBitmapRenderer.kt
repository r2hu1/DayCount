package com.voyzer.daycount.widgets

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RadialGradient
import android.graphics.RectF
import android.graphics.Shader
import android.graphics.Typeface
import android.os.Build
import android.util.LruCache
import androidx.core.content.res.ResourcesCompat
import com.voyzer.daycount.R
import kotlin.math.ceil
import kotlin.math.max
import kotlin.math.roundToInt

/**
 * Renders Geist SemiBold numerals + units, rounded-square icon chips,
 * soft corner pastel mesh blobs, and crisp progress bars as cached Bitmaps
 * so Jetpack Glance can display true Geist typography and crisp shapes.
 */
object WidgetBitmapRenderer {
    private val cache = object : LruCache<String, Bitmap>(64) {}

    @Volatile
    private var cachedGeist: Typeface? = null

    @Volatile
    private var cachedLucide: Typeface? = null

    private fun lucideFont(context: Context): Typeface? {
        cachedLucide?.let { return it }
        val loaded = try {
            ResourcesCompat.getFont(context, R.font.lucide)
        } catch (_: Exception) {
            null
        }
        if (loaded != null) cachedLucide = loaded
        return loaded
    }

    private fun geistSemiBold(context: Context): Typeface {
        cachedGeist?.let { return it }
        val loaded = try {
            val base = ResourcesCompat.getFont(context, R.font.geist)
            if (base != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                Typeface.create(base, 600, false)
            } else if (base != null) {
                Typeface.create(base, Typeface.BOLD)
            } else {
                Typeface.create(Typeface.SANS_SERIF, Typeface.BOLD)
            }
        } catch (_: Exception) {
            Typeface.create(Typeface.SANS_SERIF, Typeface.BOLD)
        }
        cachedGeist = loaded
        return loaded
    }

    /**
     * Draws [numeral] and optional [unit] on a shared baseline.
     * Unit is drawn at ~35% of numeral size with a 4dp gap.
     */
    fun renderCountBitmap(
        context: Context,
        numeral: String,
        unit: String,
        numeralSp: Float,
        textColor: Int,
        unitColor: Int,
        alignRight: Boolean = false,
        maxWidthDp: Float? = null,
    ): Bitmap {
        val density = context.resources.displayMetrics.density
        val key = "cnt|$numeral|$unit|$numeralSp|$textColor|$unitColor|$alignRight|$maxWidthDp|$density"
        cache.get(key)?.let { return it }

        val typeface = geistSemiBold(context)
        val numPx = numeralSp * density
        val unitPx = (numeralSp * 0.35f).coerceAtLeast(11f) * density
        val gapPx = 4f * density

        val numPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            this.typeface = typeface
            textSize = numPx
            color = textColor
            fontFeatureSettings = "tnum"
            letterSpacing = -0.04f
        }
        val unitPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            this.typeface = Typeface.create(Typeface.SANS_SERIF, Typeface.NORMAL)
            textSize = unitPx
            color = unitColor
        }

        var numW = numPaint.measureText(numeral)
        var unitW = if (unit.isNotEmpty()) gapPx + unitPaint.measureText(unit) else 0f
        var totalW = numW + unitW

        // Auto-shrink proportionally if constrained width would clip numeral or unit.
        if (maxWidthDp != null) {
            val maxPx = maxWidthDp * density
            if (totalW > maxPx && totalW > 0f) {
                val scale = (maxPx / totalW).coerceIn(0.55f, 1f)
                numPaint.textSize = numPx * scale
                unitPaint.textSize = unitPx * scale
                numW = numPaint.measureText(numeral)
                unitW = if (unit.isNotEmpty()) (gapPx * scale) + unitPaint.measureText(unit) else 0f
                totalW = numW + unitW
            }
        }

        val fm = numPaint.fontMetrics
        val ascent = -fm.ascent
        val descent = fm.descent
        val widthPx = max(ceil(totalW).toInt() + 2, 2)
        val heightPx = max(ceil(ascent + descent).toInt() + 2, 2)

        val bitmap = Bitmap.createBitmap(widthPx, heightPx, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val baseline = ascent + 1f
        val startX = if (alignRight) widthPx - totalW - 1f else 1f

        canvas.drawText(numeral, startX, baseline, numPaint)
        if (unit.isNotEmpty()) {
            val actualGap = if (maxWidthDp != null && numPaint.textSize < numPx) {
                gapPx * (numPaint.textSize / numPx)
            } else {
                gapPx
            }
            canvas.drawText(unit, startX + numW + actualGap, baseline, unitPaint)
        }

        cache.put(key, bitmap)
        return bitmap
    }

    /** Soft radial corner mesh blob for the Pastel widget style. */
    fun renderCornerBlobBackground(
        context: Context,
        baseColor: Int,
        blobColor: Int,
        isDark: Boolean,
    ): Bitmap {
        val key = "blob|$baseColor|$blobColor|$isDark"
        cache.get(key)?.let { return it }

        val w = 360
        val h = 360
        val bitmap = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        canvas.drawColor(baseColor)

        val alpha = if (isDark) (0.15f * 255).roundToInt() else (0.35f * 255).roundToInt()
        val blobWithAlpha = Color.argb(alpha, Color.red(blobColor), Color.green(blobColor), Color.blue(blobColor))
        val blobClear = Color.argb(0, Color.red(blobColor), Color.green(blobColor), Color.blue(blobColor))

        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            shader = RadialGradient(
                w * 0.92f,
                h * 0.08f,
                w * 1.15f,
                intArrayOf(blobWithAlpha, blobClear),
                floatArrayOf(0f, 1f),
                Shader.TileMode.CLAMP,
            )
        }
        canvas.drawRect(0f, 0f, w.toFloat(), h.toFloat(), paint)
        cache.put(key, bitmap)
        return bitmap
    }

    /** Renders a crisp rounded-square icon chip using the exact Lucide glyph when available. */
    fun renderIconChip(
        context: Context,
        iconKey: String,
        bgColor: Int,
        fgColor: Int,
        sizeDp: Float = 36f,
        iconCodePoint: Int = 0,
    ): Bitmap {
        val density = context.resources.displayMetrics.density
        val key = "chip|$iconKey|$iconCodePoint|$bgColor|$fgColor|$sizeDp|$density"
        cache.get(key)?.let { return it }

        val px = (sizeDp * density).roundToInt().coerceAtLeast(24)
        val bitmap = Bitmap.createBitmap(px, px, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)

        val radius = px * 0.33f
        val bgPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = bgColor
            style = Paint.Style.FILL
        }
        canvas.drawRoundRect(RectF(0f, 0f, px.toFloat(), px.toFloat()), radius, radius, bgPaint)

        // Draw exact Lucide glyph from bundled lucide.ttf when codePoint is synced from Flutter.
        val lucide = if (iconCodePoint > 0) lucideFont(context) else null
        if (lucide != null) {
            val glyph = String(Character.toChars(iconCodePoint))
            val textPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                typeface = lucide
                textSize = px * 0.50f
                color = fgColor
                textAlign = Paint.Align.CENTER
            }
            val fm = textPaint.fontMetrics
            val baselineY = (px / 2f) - ((fm.ascent + fm.descent) / 2f)
            canvas.drawText(glyph, px / 2f, baselineY, textPaint)
            cache.put(key, bitmap)
            return bitmap
        }

        val strokePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = fgColor
            style = Paint.Style.STROKE
            strokeWidth = px * 0.065f
            strokeCap = Paint.Cap.ROUND
            strokeJoin = Paint.Join.ROUND
        }

        val cx = px / 2f
        val cy = px / 2f
        val r = px * 0.24f

        when (iconKey.lowercase()) {
            "plane", "flight", "trip", "travel" -> {
                val p = Path().apply {
                    moveTo(cx - r, cy + r * 0.1f)
                    lineTo(cx + r, cy - r * 0.5f)
                    lineTo(cx + r * 0.15f, cy + r)
                    lineTo(cx - r * 0.05f, cy + r * 0.25f)
                    close()
                }
                canvas.drawPath(p, strokePaint)
            }
            "heart", "anniversary", "love" -> {
                val p = Path().apply {
                    moveTo(cx, cy + r * 0.85f)
                    cubicTo(cx - r * 1.3f, cy + r * 0.1f, cx - r * 0.9f, cy - r * 0.95f, cx, cy - r * 0.3f)
                    cubicTo(cx + r * 0.9f, cy - r * 0.95f, cx + r * 1.3f, cy + r * 0.1f, cx, cy + r * 0.85f)
                    close()
                }
                canvas.drawPath(p, strokePaint)
            }
            "graduation-cap", "graduationcap", "exam", "study" -> {
                val p = Path().apply {
                    moveTo(cx, cy - r * 0.65f)
                    lineTo(cx + r, cy - r * 0.1f)
                    lineTo(cx, cy + r * 0.45f)
                    lineTo(cx - r, cy - r * 0.1f)
                    close()
                }
                canvas.drawPath(p, strokePaint)
                canvas.drawLine(cx - r * 0.55f, cy + r * 0.22f, cx - r * 0.55f, cy + r * 0.72f, strokePaint)
                canvas.drawLine(cx + r * 0.55f, cy + r * 0.22f, cx + r * 0.55f, cy + r * 0.72f, strokePaint)
                canvas.drawLine(cx - r * 0.55f, cy + r * 0.72f, cx + r * 0.55f, cy + r * 0.72f, strokePaint)
            }
            "briefcase", "work", "job" -> {
                canvas.drawRoundRect(
                    RectF(cx - r * 0.95f, cy - r * 0.4f, cx + r * 0.95f, cy + r * 0.78f),
                    px * 0.06f,
                    px * 0.06f,
                    strokePaint,
                )
                canvas.drawRoundRect(
                    RectF(cx - r * 0.4f, cy - r * 0.82f, cx + r * 0.4f, cy - r * 0.4f),
                    px * 0.04f,
                    px * 0.04f,
                    strokePaint,
                )
            }
            "cake", "birthday", "party" -> {
                canvas.drawRoundRect(
                    RectF(cx - r * 0.85f, cy - r * 0.05f, cx + r * 0.85f, cy + r * 0.82f),
                    px * 0.06f,
                    px * 0.06f,
                    strokePaint,
                )
                canvas.drawLine(cx, cy - r * 0.05f, cx, cy - r * 0.55f, strokePaint)
                canvas.drawPoint(cx, cy - r * 0.8f, strokePaint)
            }
            "bike", "wrench", "service" -> {
                canvas.drawCircle(cx - r * 0.58f, cy + r * 0.42f, r * 0.38f, strokePaint)
                canvas.drawCircle(cx + r * 0.58f, cy + r * 0.42f, r * 0.38f, strokePaint)
                canvas.drawLine(cx - r * 0.58f, cy + r * 0.42f, cx, cy - r * 0.25f, strokePaint)
                canvas.drawLine(cx, cy - r * 0.25f, cx + r * 0.58f, cy + r * 0.42f, strokePaint)
                canvas.drawLine(cx - r * 0.15f, cy - r * 0.25f, cx + r * 0.3f, cy - r * 0.25f, strokePaint)
            }
            "flag", "milestone", "target" -> {
                canvas.drawLine(cx - r * 0.55f, cy + r * 0.9f, cx - r * 0.55f, cy - r * 0.85f, strokePaint)
                val p = Path().apply {
                    moveTo(cx - r * 0.55f, cy - r * 0.8f)
                    lineTo(cx + r * 0.78f, cy - r * 0.32f)
                    lineTo(cx - r * 0.55f, cy + r * 0.15f)
                }
                canvas.drawPath(p, strokePaint)
            }
            "sprout", "leaf", "habit" -> {
                canvas.drawLine(cx, cy + r * 0.9f, cx, cy - r * 0.3f, strokePaint)
                canvas.drawOval(RectF(cx - r * 0.85f, cy - r * 0.65f, cx, cy), strokePaint)
                canvas.drawOval(RectF(cx, cy - r * 0.9f, cx + r * 0.85f, cy - r * 0.2f), strokePaint)
            }
            "clock", "timer" -> {
                canvas.drawCircle(cx, cy, r * 0.88f, strokePaint)
                canvas.drawLine(cx, cy, cx, cy - r * 0.45f, strokePaint)
                canvas.drawLine(cx, cy, cx + r * 0.35f, cy + r * 0.2f, strokePaint)
            }
            else -> {
                // Clean calendar icon fallback
                canvas.drawRoundRect(
                    RectF(cx - r * 0.85f, cy - r * 0.65f, cx + r * 0.85f, cy + r * 0.85f),
                    px * 0.06f,
                    px * 0.06f,
                    strokePaint,
                )
                canvas.drawLine(cx - r * 0.85f, cy - r * 0.15f, cx + r * 0.85f, cy - r * 0.15f, strokePaint)
                canvas.drawLine(cx - r * 0.42f, cy - r * 0.92f, cx - r * 0.42f, cy - r * 0.45f, strokePaint)
                canvas.drawLine(cx + r * 0.42f, cy - r * 0.92f, cx + r * 0.42f, cy - r * 0.45f, strokePaint)
            }
        }

        cache.put(key, bitmap)
        return bitmap
    }

    /** Clean 4dp pill progress bar for Wide Until widgets. */
    fun renderProgressBar(
        context: Context,
        progress: Float,
        fillColor: Int,
        trackColor: Int,
    ): Bitmap {
        val clamped = progress.coerceIn(0f, 1f)
        val bucket = (clamped * 100).roundToInt()
        val key = "prog|$bucket|$fillColor|$trackColor"
        cache.get(key)?.let { return it }

        val w = 480
        val h = 12
        val r = h / 2f
        val bmp = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bmp)
        val trackPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = trackColor }
        canvas.drawRoundRect(RectF(0f, 0f, w.toFloat(), h.toFloat()), r, r, trackPaint)

        if (clamped > 0f) {
            val fillPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = fillColor }
            val fillW = (w * clamped).coerceAtLeast(h.toFloat())
            canvas.drawRoundRect(RectF(0f, 0f, fillW, h.toFloat()), r, r, fillPaint)
        }
        cache.put(key, bmp)
        return bmp
    }
}
