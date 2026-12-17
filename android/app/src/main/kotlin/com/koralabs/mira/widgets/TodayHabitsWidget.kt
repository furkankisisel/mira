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
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.fillMaxWidth
import androidx.glance.layout.padding
import androidx.glance.text.FontWeight
import com.koralabs.mira.R

/** Today's habits; they can be ticked right on the home screen. */
class TodayHabitsWidget : GlanceAppWidget() {
    override val sizeMode = SizeMode.Exact

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        provideContent { widgetScope().Content() }
    }

    @Composable
    private fun WidgetScope.Content() {
        val due = habits.dueToday
        val done = due.count { it.isDone }
        val progress = if (due.isEmpty()) 0f else done.toFloat() / due.size
        val banner = if (LocalSize.current.height < 200.dp) 78f else 96f
        val ink = Color(SkyTone.at(hour).ink)
        WidgetSurface(colors.surface, "habits", padding = 0.dp) {
            Column(modifier = GlanceModifier.fillMaxSize()) {
                Box {
                    Picture(banner, progress, roundBottom = false) {
                        val ground = 34f
                        sky(hour, ground)
                        hillPlants(world, ground)
                        if (due.isNotEmpty()) hillTrail(world, ground, progress)
                    }
                    Column(modifier = GlanceModifier.padding(start = 16.dp, top = 9.dp)) {
                        Label(string(R.string.widget_today), 20.sp, ink, weight = FontWeight.Bold)
                        if (due.isNotEmpty()) {
                            Label(
                                if (done == due.size) {
                                    string(R.string.widget_all_done)
                                } else {
                                    "$done / ${due.size}"
                                },
                                14.sp,
                                ink,
                                weight = FontWeight.Medium,
                            )
                        }
                    }
                }
                if (due.isEmpty()) {
                    EmptyDay()
                } else {
                    LazyColumn(
                        modifier = GlanceModifier
                            .fillMaxWidth()
                            .defaultWeight()
                            .padding(start = 10.dp, top = 8.dp, end = 10.dp),
                    ) {
                        items(due, itemId = { it.id.hashCode().toLong() }) {
                            Column(GlanceModifier.fillMaxWidth().padding(bottom = 6.dp)) {
                                HabitPill(it)
                            }
                        }
                    }
                }
            }
        }
    }

    @Composable
    private fun WidgetScope.EmptyDay() {
        Column(
            modifier = GlanceModifier.fillMaxSize(),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Label(
                string(R.string.widget_no_habits_today),
                14.sp,
                colors.text,
                weight = FontWeight.Medium,
            )
            Label(string(R.string.widget_tap_to_add), 12.sp, colors.accent)
        }
    }
}

class TodayHabitsWidgetReceiver : MiraWidgetReceiver() {
    override val glanceAppWidget: GlanceAppWidget = TodayHabitsWidget()
}
