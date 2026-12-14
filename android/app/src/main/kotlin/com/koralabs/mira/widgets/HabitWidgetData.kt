package com.koralabs.mira.widgets

import android.content.Context
import android.content.SharedPreferences
import java.time.LocalDate
import java.time.temporal.ChronoUnit
import org.json.JSONObject

internal fun Context.flutterPrefs(): SharedPreferences =
    getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)

/**
 * What was ticked on the widgets and has not reached the app's own data yet.
 *
 * The app collects these when it is opened (HomeWidgetService.applyPendingTicks).
 * Until then the widgets lay them over the list the app wrote, so a tick shows at
 * once and cannot be lost, whatever the app writes in between.
 */
internal object PendingTicks {
    private fun prefs(context: Context) =
        context.getSharedPreferences("widget_pending_ticks", Context.MODE_PRIVATE)

    fun habitKey(id: String, date: LocalDate) = "habit|$date|$id"
    fun moodKey(date: LocalDate) = "mood|$date"

    fun all(context: Context): Map<String, Int> =
        prefs(context).all.mapNotNull { (key, value) -> (value as? Int)?.let { key to it } }.toMap()

    fun put(context: Context, key: String, value: Int) {
        prefs(context).edit().putInt(key, value).commit()
    }

    /** Forgets [ticks], except those that were changed again in the meantime. */
    fun confirm(context: Context, ticks: Map<String, Int>) {
        val current = all(context)
        prefs(context).edit().apply {
            ticks.forEach { (key, value) -> if (current[key] == value) remove(key) }
        }.commit()
    }
}

/** A habit as written by habitWidgetItem() in lib/services/habit_widget_data.dart. */
internal class WidgetHabit(
    private val json: JSONObject,
    private val written: LocalDate,
    private val today: LocalDate,
    private val pending: Map<String, Int>,
) {
    val id: String = json.getString("id")
    val title: String = json.optString("title")
    val emoji: String = json.optString("emoji").ifEmpty { "📌" }
    val color: Int = json.optLong("color").toInt()
    val type: String = json.optString("type")
    val unit: String = json.optString("unit")
    val room: String? = if (json.isNull("room")) null else json.getString("room")
    val isFocus: Boolean = json.optBoolean("focus")
    val target: Int = json.optInt("target")

    /** Amounts, timers and subtasks need the app, and so do room habits. */
    val canTick: Boolean = room == null && (type == "simple" || type == "checkbox")

    val progress: Int = if (written == today) json.optInt("progress") else 0
    val isDue: Boolean = isDueOn(today)
    val isDone: Boolean = isDoneOn(today)

    /** A day that is still open does not end the streak. */
    val streak: Int
        get() {
            var count = json.optInt("streakBefore")
            var day = written
            while (day < today) {
                if (isDueOn(day)) count = if (isDoneOn(day)) count + 1 else 0
                day = day.plusDays(1)
            }
            return if (isDone) count + 1 else count
        }

    /** The last seven days, today last: done, missed, or null when not due. */
    val week: List<Boolean?>
        get() = (6L downTo 0L).map { back ->
            val day = today.minusDays(back)
            if (isDueOn(day)) isDoneOn(day) else null
        }

    /** History covers the days before the list was written: '1', '0' or '-'. */
    private fun historyOn(day: LocalDate): Char? {
        val history = json.optString("history")
        val back = ChronoUnit.DAYS.between(day, written).toInt()
        return if (back in 1..history.length) history[history.length - back] else null
    }

    private fun isDueOn(day: LocalDate): Boolean {
        if (day < written) return historyOn(day).let { it != null && it != '-' }
        val ahead = ChronoUnit.DAYS.between(written, day).toInt()
        return json.optString("due").getOrNull(ahead) == '1'
    }

    private fun isDoneOn(day: LocalDate): Boolean {
        pending[PendingTicks.habitKey(id, day)]?.let { return it == 1 }
        if (day < written) return historyOn(day) == '1'
        return day == written && json.optBoolean("done")
    }
}

/** Everything the habit widgets draw, for the day they are drawn on. */
internal class HabitWidgetData(context: Context, prefs: SharedPreferences, today: LocalDate) {
    private val pending = PendingTicks.all(context)

    val own: List<WidgetHabit> = read(prefs, "flutter.widget_habits", today)
    val dueToday: List<WidgetHabit> =
        (own + read(prefs, "flutter.widget_room_habits", today)).filter { it.isDue }

    private fun read(prefs: SharedPreferences, key: String, today: LocalDate): List<WidgetHabit> =
        try {
            val json = JSONObject(prefs.getString(key, null) ?: "{}")
            val written = LocalDate.parse(json.optString("date"))
            val habits = json.getJSONArray("habits")
            List(habits.length()) { WidgetHabit(habits.getJSONObject(it), written, today, pending) }
        } catch (e: Exception) {
            emptyList()
        }
}
