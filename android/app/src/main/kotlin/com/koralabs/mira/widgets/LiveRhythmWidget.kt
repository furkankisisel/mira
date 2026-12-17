package com.koralabs.mira.widgets

import android.content.Context
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.LocalSize
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.SizeMode
import androidx.glance.appwidget.provideContent
import androidx.glance.layout.Alignment
import androidx.glance.layout.Column
import androidx.glance.layout.Row
import androidx.glance.layout.Spacer
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.fillMaxWidth
import androidx.glance.layout.height
import androidx.glance.layout.padding
import androidx.glance.text.FontWeight
import com.koralabs.mira.R
import java.time.LocalTime
import kotlin.math.min
import org.json.JSONArray

private class RhythmRange(val name: String, val start: Int, val end: Int) {
    fun contains(minute: Int) =
        if (start > end) minute >= start || minute < end else minute in start until end
}

/** The current rhythm window, what comes next, and the focus or next open habit. */
class LiveRhythmWidget : GlanceAppWidget() {
    override val sizeMode = SizeMode.Exact

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        provideContent { widgetScope().Content() }
    }

    private fun WidgetScope.schedule(): List<RhythmRange> = try {
        val json = JSONArray(stored("widget_rhythm_schedule"))
        List(json.length()) {
            val range = json.getJSONObject(it)
            RhythmRange(range.getString("window"), range.getInt("start"), range.getInt("end"))
        }
    } catch (e: Exception) {
        emptyList()
    }

    private fun emojiOf(window: String) = when (window) {
        "focus" -> "🧠"
        "energy" -> "⚡"
        "light" -> "🌤️"
        else -> "🌙"
    }

    private fun nameOf(window: String) = when (window) {
        "focus" -> R.string.widget_rhythm_focus
        "energy" -> R.string.widget_rhythm_energy
        "light" -> R.string.widget_rhythm_light
        else -> R.string.widget_rhythm_default_window
    }

    @Composable
    private fun WidgetScope.Content() {
        val schedule = schedule()
        val now = LocalTime.now().let { it.hour * 60 + it.minute }
        // Same choice as RhythmProfile.getCurrentWindow() in the app
        val current = schedule.firstOrNull { it.contains(now) }?.name ?: "reflection"
        val next = schedule
            .filter { it.name != current && it.start != it.end }
            .minByOrNull { Math.floorMod(it.start - now, 24 * 60) }
        // Without a focus for today, whatever is still open
        val due = habits.dueToday
        val habit = due.find { it.isFocus } ?: due.find { !it.isDone }
        val sky = SkyTone.at(hour)
        val ink = Color(sky.ink)
        val height = LocalSize.current.height.value
        WidgetSurface(Color(sky.hillFront), "rhythm", padding = 0.dp) {
            Picture(height, null) {
                val ground = min(66f, h * .45f)
                sky(hour, ground)
                hillPlants(world, ground)
            }
            Column(modifier = GlanceModifier.fillMaxSize().padding(12.dp)) {
                Row(
                    modifier = GlanceModifier.fillMaxWidth().padding(start = 4.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Column(modifier = GlanceModifier.defaultWeight()) {
                        Label(
                            "${emojiOf(current)} ${string(nameOf(current))}",
                            18.sp,
                            ink,
                            weight = FontWeight.Bold,
                        )
                        if (next != null) {
                            val time = LocalTime.of(next.start / 60 % 24, next.start % 60)
                            Label(
                                string(R.string.widget_rhythm_next, time, string(nameOf(next.name))),
                                13.sp,
                                ink,
                            )
                        }
                    }
                }
                Spacer(GlanceModifier.defaultWeight())
                val message = stored("focus_habit_ai_message")
                if (habit != null && habit.isFocus && message.isNotEmpty() && height >= 190) {
                    Card { Label(message, 12.sp, colors.text, maxLines = 2) }
                    Spacer(GlanceModifier.height(6.dp))
                }
                if (habit != null) {
                    HabitPill(habit)
                } else {
                    Card {
                        val free = due.isEmpty()
                        Label(
                            string(
                                if (free) R.string.widget_rhythm_no_focus else R.string.widget_all_done
                            ),
                            14.sp,
                            colors.text,
                            weight = FontWeight.Medium,
                        )
                        if (free) {
                            Label(
                                string(R.string.widget_rhythm_no_focus_hint),
                                12.sp,
                                colors.subtext,
                            )
                        }
                    }
                }
            }
        }
    }
}

/** A surface that keeps text readable on the landscape. */
@Composable
private fun WidgetScope.Card(content: @Composable () -> Unit) {
    Column(
        modifier = GlanceModifier
            .fillMaxWidth()
            .rounded(colors.surface, 18.dp)
            .padding(horizontal = 14.dp, vertical = 9.dp),
    ) {
        content()
    }
}

class LiveRhythmWidgetReceiver : MiraWidgetReceiver() {
    override val glanceAppWidget: GlanceAppWidget = LiveRhythmWidget()
}
