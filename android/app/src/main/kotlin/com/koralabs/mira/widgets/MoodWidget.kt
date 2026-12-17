package com.koralabs.mira.widgets

import android.content.Context
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.lerp
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.LocalSize
import androidx.glance.action.clickable
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.SizeMode
import androidx.glance.appwidget.provideContent
import androidx.glance.layout.Alignment
import androidx.glance.layout.Box
import androidx.glance.layout.Column
import androidx.glance.layout.Row
import androidx.glance.layout.Spacer
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.height
import androidx.glance.layout.padding
import androidx.glance.layout.size
import androidx.glance.text.FontWeight
import androidx.glance.text.TextAlign
import com.koralabs.mira.R
import kotlin.math.min

/** The colours of the mood strip (mood_tone.dart) as balls of yarn, worst first. */
private val faces = listOf(
    R.drawable.widget_mood_1 to R.string.widget_mood_1,
    R.drawable.widget_mood_2 to R.string.widget_mood_2,
    R.drawable.widget_mood_3 to R.string.widget_mood_3,
    R.drawable.widget_mood_4 to R.string.widget_mood_4,
    R.drawable.widget_mood_5 to R.string.widget_mood_5,
)

/** Today's mood; one tap on a colour records it. */
class MoodWidget : GlanceAppWidget() {
    override val sizeMode = SizeMode.Exact

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        provideContent { widgetScope().Content() }
    }

    /** 1 to 5, or null while today has no entry. */
    private fun WidgetScope.todaysMood(): Int? {
        PendingTicks.all(context)[PendingTicks.moodKey(today)]?.let { return it }
        if (stored("mood_date") != today.toString() || stored("mood_has_entry") != "true") {
            return null
        }
        return stored("mood_value").toIntOrNull()?.takeIf { it in 1..faces.size }
    }

    /**
     * The colour today's mood was picked in, on the app's strip of colours.
     * Null for a mood ticked on the widget the app has not taken in yet: that
     * one has the colour of its face.
     */
    private fun WidgetScope.todaysColor(): Color? {
        if (PendingTicks.all(context)[PendingTicks.moodKey(today)] != null) return null
        return try {
            Color(android.graphics.Color.parseColor(stored("mood_color")))
        } catch (e: Exception) {
            null
        }
    }

    /** A ball of yarn of [color], its threads a shade darker. */
    @Composable
    private fun Yarn(color: Color, size: Dp, description: String?) {
        Box(modifier = GlanceModifier.size(size)) {
            Icon(R.drawable.widget_yarn_ball, size, color, description)
            Icon(R.drawable.widget_yarn_threads, size, lerp(color, Color.Black, 0.24f))
        }
    }

    @Composable
    private fun WidgetScope.Content() {
        val mood = todaysMood()
        val color = todaysColor()
        val wide = LocalSize.current.width >= 270.dp
        WidgetSurface(colors.surface, "mood", padding = 0.dp) {
            Picture(LocalSize.current.height.value, mood) {
                weather(mood, world, colors.isDark)
            }
            Column(
                modifier = GlanceModifier.fillMaxSize().padding(12.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalAlignment = Alignment.CenterVertically,
            ) {
                if (mood != null && !wide) {
                    if (color != null) {
                        Yarn(color, 64.dp, null)
                    } else {
                        Icon(faces[mood - 1].first, 64.dp, null)
                    }
                    Spacer(GlanceModifier.height(8.dp))
                    Label(
                        string(faces[mood - 1].second),
                        17.sp,
                        colors.text,
                        weight = FontWeight.Bold,
                    )
                    Label(string(R.string.widget_today), 12.sp, colors.text)
                } else {
                    Label(
                        if (mood == null) {
                            string(R.string.widget_mood_question)
                        } else {
                            string(R.string.widget_today) + ": " + string(faces[mood - 1].second)
                        },
                        if (wide) 17.sp else 15.sp,
                        colors.text,
                        weight = FontWeight.Bold,
                        align = TextAlign.Center,
                        maxLines = 2,
                    )
                    Spacer(GlanceModifier.height(8.dp))
                    if (wide) {
                        Faces(1..5, mood, 40.dp, color)
                    } else {
                        Faces(1..3, null, 36.dp)
                        Faces(4..5, null, 36.dp)
                    }
                }
            }
        }
    }

    @Composable
    private fun WidgetScope.Faces(
        scores: IntRange,
        picked: Int?,
        size: Dp,
        pickedColor: Color? = null,
    ) {
        Row {
            scores.forEach { score ->
                val (face, name) = faces[score - 1]
                Box(
                    modifier = GlanceModifier
                        .size(size + 10.dp)
                        .clickable(pickMood(score, today)),
                    contentAlignment = Alignment.Center,
                ) {
                    if (picked == score && pickedColor != null) {
                        // Today's own colour, not the nearest of the five.
                        Yarn(pickedColor, size, string(name))
                    } else {
                        Icon(
                            face,
                            if (picked == null || picked == score) size else size * 0.7f,
                            null,
                            string(name),
                        )
                    }
                }
            }
        }
    }
}

/** The mood as weather over the hills: rain, clouds, sun, and a rainbow on top. */
private fun Scene.weather(mood: Int?, world: World, dark: Boolean) {
    val white = if (dark) 0x26FFFFFF else 0xB3FFFFFF.toInt()
    when (mood) {
        1 -> themeSky(0xFF9AA8B4.toInt(), 0xFFCFD7DA.toInt(), dark)
        2 -> themeSky(0xFFB0BEC7.toInt(), 0xFFDDE2E1.toInt(), dark)
        else -> themeSky(world.skyTop, world.skyBottom, dark)
    }
    if (mood == 5) rainbow(w * .5f, h * .95f, min(w * .46f, h * .85f))
    if (mood == null || mood >= 3) light(w * .87f, h * .12f, if (mood == 3) 9f else 11f)
    when (mood) {
        1, 2 -> {
            cloud(w * .16f, h * .14f, 1.3f, white)
            cloud(w * .84f, h * .12f, 1.5f, white)
            cloud(w * .52f, h * .07f, 1f, white)
        }
        3 -> {
            cloud(w * .8f, h * .13f, .9f, white)
            cloud(w * .16f, h * .08f, .8f, white)
        }
        else -> cloud(w * .18f, h * .09f, .8f, white)
    }
    if (mood == 1) rain(h * .2f, h * .8f)
    ridges(world, .82f)
    for ((x, size) in listOf(.07f to .2f, .14f to .14f, .93f to .22f)) {
        plant(world.plant, w * x, groundAt(w * x, .82f) + 3, h * size)
    }
}

class MoodWidgetReceiver : MiraWidgetReceiver() {
    override val glanceAppWidget: GlanceAppWidget = MoodWidget()
}
