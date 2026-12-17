package com.koralabs.mira.widgets

import android.content.Context
import androidx.compose.runtime.Composable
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
import androidx.glance.layout.padding
import androidx.glance.layout.width
import androidx.glance.text.FontWeight
import com.koralabs.mira.R
import kotlin.math.min

/** The streak of the focus habit, or the longest one, as a plant that grows with it. */
class SingleStreakWidget : GlanceAppWidget() {
    override val sizeMode = SizeMode.Exact

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        provideContent { widgetScope().Content() }
    }

    @Composable
    private fun WidgetScope.Content() {
        val chosen = stored("widget_single_habit_id")
        val habit = habits.own.find { it.id == chosen }
            ?: habits.own.find { it.isFocus }
            ?: habits.own.maxByOrNull { it.streak }
        val done = habit != null && habit.isDue && habit.isDone
        WidgetSurface(colors.surface, "habits", padding = 0.dp) {
            Picture(LocalSize.current.height.value, done to habit?.streak) {
                val ground = .78f
                themeSky(world.skyTop, world.skyBottom, colors.isDark)
                // The sun comes out once the habit is done.
                if (done) light(w * .9f, h * .47f, h * .085f)
                cloud(w * .74f, h * .4f, .7f, if (colors.isDark) 0x1AFFFFFF else 0x8CFFFFFF.toInt())
                ridges(world, ground)
                val streak = habit?.streak ?: 0
                grown(world, w * .78f, h * .88f, h * .5f, streak)
                // Every full week adds a plant to the hill.
                for (i in 0 until min(streak / 7, 4)) {
                    val x = w * listOf(.58f, .93f, .44f, .12f)[i]
                    grown(world, x, groundAt(x, ground) + 4, h * .24f, 12 + i * 4)
                }
            }
            if (habit == null) {
                Column(modifier = GlanceModifier.padding(14.dp)) {
                    Label(
                        string(R.string.widget_no_habits),
                        15.sp,
                        colors.text,
                        weight = FontWeight.Bold,
                        maxLines = 2,
                    )
                    Label(string(R.string.widget_tap_to_add), 12.sp, colors.text)
                }
            } else {
                Streak(habit)
            }
        }
    }

    @Composable
    private fun WidgetScope.Streak(habit: WidgetHabit) {
        Column(modifier = GlanceModifier.fillMaxSize().padding(start = 14.dp, top = 8.dp, end = 6.dp)) {
            Row(
                modifier = GlanceModifier.fillMaxWidth(),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Label(
                    "${habit.emoji} ${habit.title}",
                    14.sp,
                    colors.text,
                    GlanceModifier.defaultWeight(),
                    FontWeight.Bold,
                )
                if (habit.isDue) CheckMark(habit, 32.dp)
            }
            Row(verticalAlignment = Alignment.Bottom) {
                Label(habit.streak.toString(), 38.sp, colors.text, weight = FontWeight.Bold)
                Spacer(GlanceModifier.width(5.dp))
                Label(
                    strings.resources.getQuantityString(R.plurals.widget_streak_days, habit.streak),
                    14.sp,
                    colors.text,
                    GlanceModifier.padding(bottom = 7.dp),
                    FontWeight.Medium,
                )
            }
        }
    }
}

class SingleStreakWidgetReceiver : MiraWidgetReceiver() {
    override val glanceAppWidget: GlanceAppWidget = SingleStreakWidget()
}
