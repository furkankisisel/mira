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
import androidx.glance.appwidget.lazy.LazyColumn
import androidx.glance.appwidget.lazy.items
import androidx.glance.appwidget.provideContent
import androidx.glance.layout.Alignment
import androidx.glance.layout.Box
import androidx.glance.layout.Column
import androidx.glance.layout.Row
import androidx.glance.layout.Spacer
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.fillMaxWidth
import androidx.glance.layout.padding
import androidx.glance.layout.size
import androidx.glance.layout.width
import androidx.glance.text.FontWeight
import androidx.glance.text.TextAlign
import com.koralabs.mira.R

/** Running streaks, longest first, each with its last seven days. */
class AllStreaksWidget : GlanceAppWidget() {
    override val sizeMode = SizeMode.Exact

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        provideContent { widgetScope().Content() }
    }

    @Composable
    private fun WidgetScope.Content() {
        val running = habits.own.filter { it.streak > 0 }.sortedByDescending { it.streak }
        val streaks = running.take(7).map { it.streak }
        val ink = Color(SkyTone.at(hour).ink)
        WidgetSurface(colors.surface, "habits", padding = 0.dp) {
            Column(modifier = GlanceModifier.fillMaxSize()) {
                Box {
                    val banner = if (LocalSize.current.height < 200.dp) 70f else 92f
                    Picture(banner, streaks, roundBottom = false) {
                        val ground = 24f
                        sky(hour, ground)
                        garden(world, ground, streaks)
                    }
                    Label(
                        string(R.string.widget_all_streaks_title),
                        20.sp,
                        ink,
                        GlanceModifier.padding(start = 16.dp, top = 10.dp),
                        FontWeight.Bold,
                    )
                }
                if (running.isEmpty()) {
                    Column(
                        modifier = GlanceModifier.fillMaxSize(),
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalAlignment = Alignment.CenterVertically,
                    ) {
                        Label(
                            string(R.string.widget_all_streaks_empty),
                            14.sp,
                            colors.text,
                            weight = FontWeight.Medium,
                        )
                        Label(
                            string(R.string.widget_all_streaks_empty_hint),
                            12.sp,
                            colors.accent,
                        )
                    }
                } else {
                    LazyColumn(
                        modifier = GlanceModifier
                            .fillMaxWidth()
                            .defaultWeight()
                            .padding(start = 12.dp, top = 6.dp, end = 14.dp),
                    ) {
                        items(running, itemId = { it.id.hashCode().toLong() }) { StreakRow(it) }
                    }
                }
            }
        }
    }

    @Composable
    private fun WidgetScope.StreakRow(habit: WidgetHabit) {
        val color = Color(habit.color)
        Row(
            modifier = GlanceModifier.fillMaxWidth().padding(vertical = 4.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            EmojiBadge(habit.emoji, colors.tint(color), 30.dp)
            Spacer(GlanceModifier.width(10.dp))
            Label(
                habit.title,
                14.sp,
                colors.text,
                GlanceModifier.defaultWeight(),
                FontWeight.Medium,
            )
            if (LocalSize.current.width >= 240.dp) {
                // One row, so the seven dots count as one child of the outer row.
                Row {
                    habit.week.forEach { done ->
                        Box(GlanceModifier.size(13.dp), contentAlignment = Alignment.Center) {
                            Icon(
                                R.drawable.widget_circle,
                                if (done == null) 4.dp else 9.dp,
                                if (done == true) color else colors.faint,
                            )
                        }
                    }
                }
            }
            Label(
                habit.streak.toString(),
                16.sp,
                colors.text,
                GlanceModifier.width(38.dp),
                FontWeight.Bold,
                TextAlign.End,
            )
        }
    }
}

class AllStreaksWidgetReceiver : MiraWidgetReceiver() {
    override val glanceAppWidget: GlanceAppWidget = AllStreaksWidget()
}
