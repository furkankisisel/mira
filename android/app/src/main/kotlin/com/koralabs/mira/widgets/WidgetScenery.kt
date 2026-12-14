package com.koralabs.mira.widgets

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.Path
import android.graphics.PathMeasure
import android.graphics.RectF
import android.graphics.Shader
import android.os.Build
import kotlin.math.PI
import kotlin.math.max
import kotlin.math.min
import kotlin.math.sin

private fun mix(a: Int, b: Int, t: Float): Int {
    fun part(shift: Int) =
        (((a ushr shift) and 255) * (1 - t) + ((b ushr shift) and 255) * t).toInt() shl shift
    return part(24) or part(16) or part(8) or part(0)
}

private fun Int.alpha(value: Float) = (this and 0xFFFFFF) or ((value * 255).toInt() shl 24)

internal enum class Plant { PINE, PALM, CACTUS, SNOW_PINE, LAVENDER }

/** The places of room_world.dart, in the same order and colours. */
internal enum class World(
    skyTop: Long,
    skyBottom: Long,
    ridge: Long,
    mountain: Long,
    mountainShade: Long,
    ground: Long,
    accent: Long,
    val plant: Plant,
) {
    FOREST(
        0xFFA9CFD4, 0xFFEAF1E4, 0xFFB5CDBE, 0xFF86A98E, 0xFF739880, 0xFF5F8569, 0xFFD9785F,
        Plant.PINE,
    ),
    COAST(
        0xFFA4CFE0, 0xFFF6EBD5, 0xFF8DBBC6, 0xFFDCC59C, 0xFFCBB184, 0xFFC2A873, 0xFFE0705C,
        Plant.PALM,
    ),
    CANYON(
        0xFFF0CDA6, 0xFFFAEBD3, 0xFFE5B58F, 0xFFCF8E6A, 0xFFBB7A58, 0xFFA7694B, 0xFF4E7F7C,
        Plant.CACTUS,
    ),
    SNOW(
        0xFFB0C6DC, 0xFFEFF3F5, 0xFFC6D3DE, 0xFFA3B7CA, 0xFF8FA5BA, 0xFFDDE6EC, 0xFFD06A62,
        Plant.SNOW_PINE,
    ),
    HEATH(
        0xFFB9AFCF, 0xFFF6D9C8, 0xFFB5A3C2, 0xFF917FA6, 0xFF7E6C95, 0xFF6C6A82, 0xFFE3A24F,
        Plant.LAVENDER,
    );

    val skyTop = skyTop.toInt()
    val skyBottom = skyBottom.toInt()
    val ridge = ridge.toInt()
    val mountain = mountain.toInt()
    val mountainShade = mountainShade.toInt()
    val ground = ground.toInt()
    val accent = accent.toInt()

    companion object {
        /** RoomWorld.forEmoji: every member sees the same place. */
        fun ofRoom(emoji: String): World = when (emoji) {
            "🏠", "🏃" -> FOREST
            "🎯", "📚" -> HEATH
            "🧘", "🎨", "💡" -> COAST
            "🌟", "🏆", "🚀" -> SNOW
            "🔥", "💪" -> CANYON
            else -> entries[emoji.codePoints().sum() % entries.size]
        }

        /** A landscape that goes with each theme of theme_variations.dart. */
        fun ofTheme(primary: String): World = when (primary.lowercase()) {
            "#c07355", "#c28135" -> CANYON // terracotta, amber
            "#4a6e82", "#525252" -> SNOW // fjord, basalt
            "#9e846a" -> COAST // sandstone
            "#7a688a" -> HEATH // heather
            else -> FOREST // cotton, moss
        }
    }
}

/** SkyTone of sky_painter.dart: sky and land at a given hour. */
internal class SkyTone(val top: Int, val bottom: Int, val hillBack: Int, val hillFront: Int) {
    val ink = if (Color.luminance(top) < 0.28f) 0xFFF6F3EC.toInt() else 0xFF26302F.toInt()

    companion object {
        private fun tone(top: Long, bottom: Long, back: Long, front: Long) =
            SkyTone(top.toInt(), bottom.toInt(), back.toInt(), front.toInt())

        private val night = tone(0xFF232C44, 0xFF3F4866, 0xFF2F3A50, 0xFF222C3D)
        private val keys = listOf(
            0f to night,
            5f to night,
            6.5f to tone(0xFF8E97B5, 0xFFF1C7AE, 0xFF8C93A0, 0xFF66766F),
            8.5f to tone(0xFFB5D2DB, 0xFFF5E6CC, 0xFFA9BFAE, 0xFF83A089),
            13f to tone(0xFFA9D0DC, 0xFFE3EFEA, 0xFFA6C3A4, 0xFF7FA282),
            17f to tone(0xFFB9CFD3, 0xFFF6DFB6, 0xFFB0B88F, 0xFF869A73),
            19.3f to tone(0xFF8F84A3, 0xFFEFB08E, 0xFF8D7F8E, 0xFF63666F),
            21f to night,
            24f to night,
        )

        fun at(hour: Float): SkyTone {
            val i = keys.indexOfFirst { hour <= it.first }.coerceAtLeast(1)
            val (start, a) = keys[i - 1]
            val (end, b) = keys[i]
            val t = (hour - start) / (end - start)
            return SkyTone(
                mix(a.top, b.top, t),
                mix(a.bottom, b.bottom, t),
                mix(a.hillBack, b.hillBack, t),
                mix(a.hillFront, b.hillFront, t),
            )
        }

        fun nightAmount(hour: Float): Float = when {
            hour >= 21 || hour <= 5 -> 1f
            hour > 19.3f -> (hour - 19.3f) / 1.7f
            hour < 6.5f -> (6.5f - hour) / 1.5f
            else -> 0f
        }
    }
}

/**
 * Draws a picture of [width] x [height] dp. Widget pictures travel to the
 * launcher as bitmaps, so they are kept at two pixels per dp.
 */
internal fun drawScene(
    context: Context,
    width: Float,
    height: Float,
    roundBottom: Boolean = true,
    draw: Scene.() -> Unit,
): Bitmap {
    val scale = min(context.resources.displayMetrics.density, 2f)
    val bitmap = Bitmap.createBitmap(
        max(1, (width * scale).toInt()),
        max(1, (height * scale).toInt()),
        Bitmap.Config.ARGB_8888,
    )
    val canvas = Canvas(bitmap)
    canvas.scale(bitmap.width / width, bitmap.height / height)
    // From Android 12 on the launcher rounds the whole widget itself.
    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
        val corner = 24f
        val bottom = if (roundBottom) height else height + corner
        val shape = Path()
        shape.addRoundRect(RectF(0f, 0f, width, bottom), corner, corner, Path.Direction.CW)
        canvas.clipPath(shape)
    }
    Scene(canvas, width, height).draw()
    return bitmap
}

/** The app's landscapes: rooms (room_world.dart) and the sky (sky_painter.dart). */
internal class Scene(val canvas: Canvas, val w: Float, val h: Float) {
    /** How far all colours sink into the night. */
    var dusk = 0f

    private fun tone(color: Int) = if (dusk > 0) mix(color, 0xFF1A2230.toInt(), dusk) else color
    private fun tone(color: Long) = tone(color.toInt())

    fun fill(color: Int) = Paint(Paint.ANTI_ALIAS_FLAG).apply { this.color = color }

    private fun line(color: Int, width: Float) = fill(color).apply {
        style = Paint.Style.STROKE
        strokeWidth = width
        strokeCap = Paint.Cap.ROUND
        strokeJoin = Paint.Join.ROUND
    }

    private fun gradient(top: Int, bottom: Int) {
        val paint = Paint()
        paint.shader =
            LinearGradient(0f, 0f, 0f, h, tone(top), tone(bottom), Shader.TileMode.CLAMP)
        canvas.drawRect(0f, 0f, w, h, paint)
    }

    private fun land(color: Int, y: (Float) -> Float) {
        val path = Path()
        path.moveTo(0f, h)
        var x = 0f
        while (x <= w + 4) {
            path.lineTo(x, y(x))
            x += 4
        }
        path.lineTo(w + 8, h)
        path.close()
        canvas.drawPath(path, fill(color))
    }

    // ---- The sky of the day ----

    /** The sky at [hour] over hills that are [ground] dp high. */
    fun sky(hour: Float, ground: Float) {
        val sky = SkyTone.at(hour)
        val night = SkyTone.nightAmount(hour)
        gradient(sky.top, sky.bottom)
        if (night > 0) stars(night * .7f)
        val horizon = h - ground
        val isDay = hour in 6f..20f
        val p = if (isDay) (hour - 6) / 14 else ((hour + 4) % 24) / 10
        val x = w * (.6f + .34f * p) // the left side belongs to the text
        val y = horizon + 14 - sin(p * PI.toFloat()) * (horizon - 14)
        if (isDay) sun(x, y, 14f) else moon(x, y)
        if (night < 1) {
            val white = Color.WHITE.alpha(.55f * (1 - night))
            cloud(.66f * w, .42f * h, 1f, white)
            cloud(.9f * w, .2f * h, .7f, white)
        }
        land(sky.hillBack) { hill(it, horizon - 8, 14f, .9f) }
        land(sky.hillFront) { frontHill(it, ground) }
        dusk = night * .5f // what stands on the hills
    }

    private fun stars(strength: Float) {
        for ((x, y, r) in stars) {
            canvas.drawCircle(x * w, y * h, r, fill(Color.WHITE.alpha(strength)))
        }
    }

    private fun hill(x: Float, top: Float, height: Float, phase: Float): Float {
        val f = x / w
        return top + sin(f * 4.2f + phase) * height * .6f +
            sin(f * 9 + phase * 2) * height * .25f
    }

    private fun frontHill(x: Float, ground: Float) = hill(x, h - ground + 8, 9f, 2.4f)

    private fun sun(x: Float, y: Float, r: Float) {
        canvas.drawCircle(x, y, r * 1.93f, fill(0x33FFF3CF))
        canvas.drawCircle(x, y, r * 1.43f, fill(0x55FFEFC0))
        canvas.drawCircle(x, y, r, fill(tone(0xFFF7D486)))
    }

    private fun moon(x: Float, y: Float, r: Float = 13f) {
        val disc = Path().apply { addCircle(x, y, r, Path.Direction.CW) }
        val bite = Path().apply {
            addCircle(x + r * .46f, y - r * .31f, r * .85f, Path.Direction.CW)
        }
        disc.op(bite, Path.Op.DIFFERENCE)
        canvas.drawPath(disc, fill(0xFFF3ECD9.toInt()))
    }

    fun cloud(x: Float, y: Float, scale: Float, color: Int) {
        val path = Path()
        path.addRoundRect(RectF(-26f, 0f, 26f, 13f), 7f, 7f, Path.Direction.CW)
        path.addOval(RectF(-16f, -9f, 5f, 11f), Path.Direction.CW)
        path.addOval(RectF(-1f, -5f, 15f, 11f), Path.Direction.CW)
        canvas.save()
        canvas.translate(x, y)
        canvas.scale(scale, scale)
        canvas.drawPath(path, fill(color))
        canvas.restore()
    }

    /** The way over the front hill: walked up to [progress], a flag at its end. */
    fun hillTrail(world: World, ground: Float, progress: Float) {
        val lift = 8f
        val end = w - 26
        val path = Path()
        var x = 18f
        path.moveTo(x, frontHill(x, ground) + lift)
        while (x < end) {
            x = min(x + 4, end)
            path.lineTo(x, frontHill(x, ground) + lift)
        }
        dashes(path, 4f, line(Color.WHITE.alpha(.6f), 2f))
        val done = progress.coerceIn(0f, 1f)
        val measure = PathMeasure(path, false)
        if (done > 0) {
            val walked = Path()
            measure.getSegment(0f, measure.length * done, walked, true)
            canvas.drawPath(walked, line(Color.WHITE, 3f))
        }
        flag(end, frontHill(end, ground) + lift, 130f, done, world.accent)
        val at = FloatArray(2)
        measure.getPosTan(measure.length * done, at, null)
        canvas.drawCircle(at[0], at[1], 6.5f, fill(Color.WHITE))
        canvas.drawCircle(at[0], at[1], 4.2f, fill(world.accent))
    }

    /** A few plants of [world] on the front hill of [sky]. */
    fun hillPlants(world: World, ground: Float) {
        for ((x, size) in listOf(.46f to 24f, .51f to 16f, .74f to 19f)) {
            plant(world.plant, x * w, frontHill(x * w, ground) + 2, size)
        }
    }

    /** One plant on the hill for every streak, the longest on the right. */
    fun garden(world: World, ground: Float, streaks: List<Int>) {
        val step = min(36f, (w * .56f) / max(1, streaks.size))
        streaks.forEachIndexed { i, streak ->
            val x = w - 24 - step * i
            grown(world, x, frontHill(x, ground) + 3, h * .6f, streak)
        }
    }

    // ---- The landscape of the theme ----

    /**
     * The sky behind a theme landscape. In the dark theme it is night there, so
     * light text can stand on it.
     */
    fun themeSky(top: Int, bottom: Int, dark: Boolean) {
        if (dark) dusk = .7f
        gradient(top, bottom)
        if (dark) {
            stars(.45f)
            dusk = .5f
        }
    }

    /** The sun, or the moon in the dark theme. */
    fun light(x: Float, y: Float, r: Float) = if (dusk > 0) moon(x, y, r) else sun(x, y, r)

    /** Ridge and hills whose front one begins at [ground] (0..1 of the height). */
    fun ridges(world: World, ground: Float) {
        land(tone(world.ridge)) {
            val f = it / w
            h * (ground - .14f + sin(f * 7 + 1) * .05f + sin(f * 15) * .018f)
        }
        land(tone(world.mountain)) { h * (ground - .03f + sin(it / w * 5 + 3.4f) * .05f) }
        land(tone(world.ground)) { groundAt(it, ground) }
    }

    fun groundAt(x: Float, ground: Float) = h * (ground + .025f + sin(x / w * 5 + 2.2f) * .022f)

    /** A seedling that becomes a full plant within a month. */
    fun grown(world: World, x: Float, y: Float, full: Float, streak: Int) {
        if (streak < 3) {
            sprout(x, y, full * (.2f + .05f * streak))
        } else {
            plant(world.plant, x, y, full * (.42f + .58f * min(streak, 30) / 30f))
        }
    }

    private fun sprout(x: Float, y: Float, s: Float) {
        canvas.drawLine(x, y, x, y - s * .7f, line(tone(0xFF4F7F55), max(1.6f, s * .1f)))
        for (side in listOf(-1, 1)) {
            val leaf = Path()
            leaf.moveTo(x, y - s * .6f)
            leaf.quadTo(x + side * s * .1f, y - s * 1.1f, x + side * s * .55f, y - s)
            leaf.quadTo(x + side * s * .5f, y - s * .6f, x, y - s * .6f)
            canvas.drawPath(leaf, fill(tone(0xFF6FA36F)))
        }
    }

    fun rain(top: Float, bottom: Float) {
        val paint = line(Color.WHITE.alpha(if (dusk > 0) .3f else .65f), 1.6f)
        for (i in 0 until 26) {
            val x = w * ((i * .381f) % 1f)
            val y = top + (bottom - top) * ((i * .617f) % 1f)
            canvas.drawLine(x, y, x - 3, y + 9, paint)
        }
    }

    fun rainbow(x: Float, y: Float, r: Float) {
        val bands = listOf(0xFFE08A7D, 0xFFEBC07A, 0xFFA9C98F, 0xFF8DBBD0, 0xFFB3A0CC)
        bands.forEachIndexed { i, color ->
            canvas.drawCircle(x, y, r - i * 4.2f, line(tone(color).alpha(.75f), 4.4f))
        }
    }

    // ---- The room's mountain ----

    /** RoomWorldPainter: [flag] is how far up its pole the team's flag is. */
    fun mountain(world: World, flag: Float) {
        gradient(world.skyTop, world.skyBottom)
        canvas.drawCircle(w * .16f, h * .24f, h * .085f, fill(tone(0xFFFBEBC3)))
        val white = Color.WHITE.alpha(if (dusk > 0) .13f else .6f)
        cloud(w * .36f, h * .17f, h * .0046f, white)
        cloud(w * .9f, h * .3f, h * .0035f, white)
        land(tone(world.ridge)) {
            val f = it / w
            h * (.62f + sin(f * 7 + 1) * .05f + sin(f * 15) * .018f)
        }

        val px = w * .665f
        val py = h * .22f
        val slope = listOf(
            px + w * .035f to py, w * .755f to h * .42f, w * .82f to h * .5f,
            w * .92f to h * .74f, w * 1.02f to h,
        )
        canvas.drawPath(
            polygon(
                listOf(
                    w * .2f to h, w * .41f to h * .66f, w * .49f to h * .56f,
                    w * .58f to h * .33f, px - w * .022f to py,
                ) + slope
            ),
            fill(tone(world.mountain)),
        )
        canvas.drawPath(
            polygon(
                slope + listOf(
                    w * .86f to h, w * .8f to h * .7f, w * .74f to h * .56f, w * .72f to h * .4f,
                )
            ),
            fill(tone(world.mountainShade)),
        )
        land(tone(world.ground)) { h * (.835f + sin(it / w * 5 + 2.2f) * .022f) }
        dashes(
            trail(),
            h * .024f,
            line(Color.WHITE.alpha(if (dusk > 0) .42f else .85f), max(1.8f, h * .0125f)),
        )
        flag(px - w * .012f, py, h, flag, world.accent)
        for ((x, y, s) in listOf(
            Triple(.05f, .83f, .9f), Triple(.125f, .85f, .65f), Triple(.93f, .87f, 1f),
            Triple(.985f, .85f, .75f), Triple(.3f, .815f, .6f),
        )) {
            plant(world.plant, w * x, h * y, h * .2f * s)
        }
    }

    private fun polygon(points: List<Pair<Float, Float>>) = Path().apply {
        points.forEachIndexed { i, (x, y) -> if (i == 0) moveTo(x, y) else lineTo(x, y) }
        close()
    }

    /** RoomTrail: from the camp at the bottom left to the flag on the summit. */
    fun trail(): Path {
        val pts = trailPoints.map { (x, y) -> x * w to y * h }
        val path = Path()
        path.moveTo(pts[0].first, pts[0].second)
        for (i in 0 until pts.size - 1) {
            val p0 = pts[max(0, i - 1)]
            val p1 = pts[i]
            val p2 = pts[i + 1]
            val p3 = pts[min(pts.size - 1, i + 2)]
            path.cubicTo(
                p1.first + (p2.first - p0.first) / 6, p1.second + (p2.second - p0.second) / 6,
                p2.first - (p3.first - p1.first) / 6, p2.second - (p3.second - p1.second) / 6,
                p2.first, p2.second,
            )
        }
        return path
    }

    private fun dashes(path: Path, dash: Float, paint: Paint) {
        val measure = PathMeasure(path, false)
        var d = 0f
        while (d < measure.length) {
            val piece = Path()
            measure.getSegment(d, d + dash, piece, true)
            canvas.drawPath(piece, paint)
            d += dash * 2.3f
        }
    }

    private fun flag(x: Float, y: Float, scale: Float, up: Float, color: Int) {
        val pole = scale * .165f
        canvas.drawLine(x, y, x, y - pole, line(tone(0xFF5B4B3F), max(1.6f, scale * .011f)))
        val fh = scale * .07f
        val fw = -scale * .12f // flies to the left, off the trail
        val top = y - fh - (pole - fh) * up.coerceIn(0f, 1f)
        val path = Path()
        path.moveTo(x, top)
        path.quadTo(x + fw * .5f, top - fh * .18f, x + fw, top + fh * .12f)
        path.lineTo(x + fw * .8f, top + fh * .55f)
        path.lineTo(x + fw, top + fh * .95f)
        path.quadTo(x + fw * .5f, top + fh * .8f, x, top + fh)
        path.close()
        canvas.drawPath(path, fill(color))
    }

    /** ([x], [y]) is where the plant touches the ground. */
    fun plant(plant: Plant, x: Float, y: Float, s: Float) {
        val trunk = line(tone(0xFF7A6250), s * .09f)
        fun tier(top: Float, bottom: Float, half: Float) = polygon(
            listOf(x to y - s * top, x + s * half to y - s * bottom, x - s * half to y - s * bottom)
        )
        when (plant) {
            Plant.PINE, Plant.SNOW_PINE -> {
                val snow = plant == Plant.SNOW_PINE
                canvas.drawLine(x, y, x, y - s * .25f, trunk)
                val green = fill(tone(if (snow) 0xFF6F8C8E else 0xFF446B54))
                canvas.drawPath(tier(.72f, .18f, .27f), green)
                canvas.drawPath(tier(1f, .48f, .2f), green)
                if (snow) canvas.drawPath(tier(1f, .78f, .085f), fill(tone(Color.WHITE)))
            }
            Plant.PALM -> {
                val tx = x + s * .12f
                val ty = y - s * .78f
                val stem = Path()
                stem.moveTo(x, y)
                stem.quadTo(x + s * .02f, y - s * .45f, tx, ty)
                canvas.drawPath(stem, trunk)
                val leaf = Path()
                leaf.quadTo(s * .2f, -s * .12f, s * .42f, s * .05f)
                leaf.quadTo(s * .2f, s * .06f, 0f, 0f)
                for (angle in listOf(-2.9, -2.3, -1.4, -.6, .05)) {
                    canvas.save()
                    canvas.translate(tx, ty)
                    canvas.rotate(Math.toDegrees(angle).toFloat())
                    canvas.drawPath(leaf, fill(tone(0xFF5E8E6C)))
                    canvas.restore()
                }
            }
            Plant.CACTUS -> {
                val green = tone(0xFF5F8468)
                canvas.drawLine(x, y, x, y - s * .72f, line(green, s * .17f))
                val arms = Path()
                arms.moveTo(x, y - s * .28f)
                arms.rLineTo(-s * .22f, 0f)
                arms.rLineTo(0f, -s * .2f)
                arms.moveTo(x, y - s * .4f)
                arms.rLineTo(s * .22f, 0f)
                arms.rLineTo(0f, -s * .16f)
                canvas.drawPath(arms, line(green, s * .12f))
            }
            Plant.LAVENDER -> {
                val stem = line(tone(0xFF7C8A72), s * .05f)
                val bloom = fill(tone(0xFFC39BD0))
                for ((dx, len) in listOf(-.2f to .55f, 0f to .75f, .2f to .6f)) {
                    val tx = x + s * dx * 1.3f
                    val ty = y - s * len
                    canvas.drawLine(x + s * dx * .5f, y, tx, ty, stem)
                    for (i in 0 until 3) {
                        canvas.drawCircle(tx, ty + s * .09f * i, s * (.05f + .012f * i), bloom)
                    }
                }
            }
        }
    }

    private companion object {
        val stars = listOf(
            Triple(.08f, .16f, 1.3f), Triple(.24f, .56f, .9f), Triple(.31f, .12f, 1.1f),
            Triple(.42f, .33f, .8f), Triple(.5f, .1f, 1.4f), Triple(.58f, .46f, .9f),
            Triple(.67f, .2f, 1.1f), Triple(.74f, .5f, .8f), Triple(.83f, .13f, 1.3f),
            Triple(.9f, .4f, 1f), Triple(.96f, .22f, .8f), Triple(.14f, .6f, .8f),
        )
        val trailPoints = listOf(
            .06f to .9f, .24f to .88f, .42f to .885f, .6f to .82f, .78f to .74f, .7f to .64f,
            .56f to .56f, .6f to .46f, .7f to .39f, .715f to .3f, .695f to .235f,
        )
    }
}
