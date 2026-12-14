package com.koralabs.mira.widgets

import android.content.Context
import androidx.glance.GlanceId
import androidx.glance.action.ActionParameters
import androidx.glance.action.actionParametersOf
import androidx.glance.appwidget.action.ActionCallback
import androidx.glance.appwidget.action.actionRunCallback
import androidx.glance.appwidget.updateAll
import java.time.LocalDate

private val keyParam = ActionParameters.Key<String>("key")
private val valueParam = ActionParameters.Key<Int>("value")

/** Ticks or unticks [habit] for [date], the day the widget was drawn for. */
internal fun tickHabit(habit: WidgetHabit, date: LocalDate) =
    actionRunCallback<TickHabitAction>(
        actionParametersOf(
            keyParam to PendingTicks.habitKey(habit.id, date),
            valueParam to if (habit.isDone) 0 else 1,
        )
    )

/** Records [score] (1 to 5) as the mood of [date]. */
internal fun pickMood(score: Int, date: LocalDate) =
    actionRunCallback<PickMoodAction>(
        actionParametersOf(keyParam to PendingTicks.moodKey(date), valueParam to score)
    )

private fun store(context: Context, parameters: ActionParameters) {
    PendingTicks.put(context, parameters[keyParam] ?: return, parameters[valueParam] ?: return)
    WidgetRevision.bump()
}

internal class TickHabitAction : ActionCallback {
    override suspend fun onAction(
        context: Context,
        glanceId: GlanceId,
        parameters: ActionParameters,
    ) {
        store(context, parameters)
        TodayHabitsWidget().updateAll(context)
        SingleStreakWidget().updateAll(context)
        LiveRhythmWidget().updateAll(context)
        AllStreaksWidget().updateAll(context)
    }
}

internal class PickMoodAction : ActionCallback {
    override suspend fun onAction(
        context: Context,
        glanceId: GlanceId,
        parameters: ActionParameters,
    ) {
        store(context, parameters)
        MoodWidget().updateAll(context)
    }
}
