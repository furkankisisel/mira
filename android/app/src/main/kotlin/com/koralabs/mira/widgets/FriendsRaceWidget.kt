package com.koralabs.mira.widgets

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.BitmapShader
import android.graphics.Matrix
import android.graphics.Paint
import android.graphics.PathMeasure
import android.graphics.Shader
import android.graphics.Typeface
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.LocalSize
import androidx.glance.action.ActionParameters
import androidx.glance.action.actionParametersOf
import androidx.glance.action.clickable
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.LinearProgressIndicator
import androidx.glance.appwidget.SizeMode
import androidx.glance.appwidget.action.ActionCallback
import androidx.glance.appwidget.action.actionRunCallback
import androidx.glance.appwidget.provideContent
import androidx.glance.appwidget.updateAll
import androidx.glance.layout.Alignment
import androidx.glance.layout.Box
import androidx.glance.layout.Column
import androidx.glance.layout.Row
import androidx.glance.layout.Spacer
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.fillMaxWidth
import androidx.glance.layout.height
import androidx.glance.layout.padding
import androidx.glance.layout.size
import androidx.glance.layout.width
import androidx.glance.text.FontWeight
import androidx.glance.unit.ColorProvider
import com.koralabs.mira.R
import java.time.LocalDate
import java.time.temporal.ChronoUnit
import kotlin.math.max
import kotlin.math.min
import org.json.JSONObject

private class Racer(json: JSONObject, isToday: Boolean, habits: Int) {
    val uid: String = json.getString("uid")
    val name: String = json.getString("name")
    val avatar: String = json.optString("avatar")
    val isMe: Boolean = json.optBoolean("me")

    // A new day starts with the streak bonus only (room_score_model.dart)
    val done: Int = if (isToday) json.getInt("done") else 0
    val points: Int =
        if (isToday) json.getInt("points") else min(json.getInt("streak") * 12, 120)
    val progress: Float = if (habits == 0) 0f else min(1f, done.toFloat() / habits)
}

/** A room as written by roomRaceItem() in lib/services/room_race_data.dart. */
private class RaceRoom(json: JSONObject, date: LocalDate, today: LocalDate) {
    val name: String = json.getString("name")
    val emoji: String = json.optString("emoji")
    val hasTasks: Boolean = json.getInt("tasks") > 0

    /** How many tasks are due today; "due" covers the days from [date] on. */
    val habits: Int = json.getJSONArray("due").let {
        it.getInt(ChronoUnit.DAYS.between(date, today).toInt().coerceIn(0, it.length() - 1))
    }
    val racers: List<Racer> = json.getJSONArray("members").let { list ->
        List(list.length()) { Racer(list.getJSONObject(it), date == today, habits) }
            .sortedByDescending { it.points }
    }
    val done: Int = racers.sumOf { it.done }
    val goal: Int = racers.size * habits
    val progress: Float = if (goal == 0) 0f else min(1f, done.toFloat() / goal)
}

private const val SHOWN_ROOM = "race_room"

private fun Context.raceState() = getSharedPreferences("widget_race", Context.MODE_PRIVATE)

/** Friends climbing the room's mountain: whoever gets more done stands higher. */
class FriendsRaceWidget : GlanceAppWidget() {
    override val sizeMode = SizeMode.Exact

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        provideContent { widgetScope().Content() }
    }

    private fun WidgetScope.rooms(): List<RaceRoom> = try {
        val json = JSONObject(stored("widget_race"))
        val date = LocalDate.parse(json.getString("date"))
        val rooms = json.getJSONArray("rooms")
        List(rooms.length()) { RaceRoom(rooms.getJSONObject(it), date, today) }
    } catch (e: Exception) {
        emptyList()
    }

    @Composable
    private fun WidgetScope.Content() {
        val rooms = remember(this) { rooms() }
        val index = context.raceState().getInt(SHOWN_ROOM, 0)
        val room = if (rooms.isEmpty()) null else rooms[index % rooms.size]
        val size = LocalSize.current
        val rows = if (room == null) {
            0
        } else {
            ((size.height.value - 200) / 26).toInt().coerceIn(0, min(room.racers.size, 3))
        }
        val panel = 66f + if (rows > 0) rows * 26f + 8 else 0f
        val scene = max(size.height.value - panel, 40f)
        val world = World.ofRoom(room?.emoji.orEmpty().ifEmpty { "🏠" })
        WidgetSurface(colors.surface, "rooms", padding = 0.dp) {
            Column(modifier = GlanceModifier.fillMaxSize()) {
                Picture(scene, room, roundBottom = false) {
                    if (colors.isDark) dusk = .5f
                    mountain(world, room?.progress ?: .5f)
                    if (room != null) climbers(room.racers, world)
                }
                Column(
                    modifier = GlanceModifier
                        .fillMaxWidth()
                        .height(panel.dp)
                        .padding(start = 14.dp, end = 14.dp, bottom = 2.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    if (room == null) {
                        Label(
                            string(R.string.widget_race_empty),
                            15.sp,
                            colors.text,
                            weight = FontWeight.Bold,
                        )
                        Label(string(R.string.widget_race_empty_hint), 12.sp, colors.accent)
                    } else {
                        Header(room, if (rooms.size > 1) index % rooms.size + 1 else null)
                        Status(room, Color(world.accent))
                        if (rows > 0) {
                            Spacer(GlanceModifier.height(8.dp))
                            Ranking(room, rows)
                        }
                    }
                }
            }
        }
    }

    /** [next] is the room to show after this one. */
    @Composable
    private fun WidgetScope.Header(room: RaceRoom, next: Int?) {
        Row(
            modifier = GlanceModifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Label(
                "${room.emoji} ${room.name}".trim(),
                15.sp,
                colors.text,
                GlanceModifier.defaultWeight(),
                FontWeight.Bold,
            )
            if (room.goal > 0) {
                Label("${room.done}/${room.goal}", 13.sp, colors.subtext, weight = FontWeight.Bold)
            }
            if (next != null) {
                Box(
                    modifier = GlanceModifier
                        .size(width = 36.dp, height = 28.dp)
                        .clickable(
                            actionRunCallback<NextRoomAction>(actionParametersOf(roomParam to next))
                        ),
                    contentAlignment = Alignment.CenterEnd,
                ) {
                    Icon(
                        R.drawable.widget_chevron,
                        22.dp,
                        colors.subtext,
                        string(R.string.widget_race_next_room),
                    )
                }
            }
        }
    }

    @Composable
    private fun WidgetScope.Status(room: RaceRoom, accent: Color) {
        Label(status(room), 12.sp, colors.subtext, weight = FontWeight.Medium)
        if (room.goal > 0) {
            Spacer(GlanceModifier.height(5.dp))
            LinearProgressIndicator(
                progress = room.progress,
                modifier = GlanceModifier.fillMaxWidth().height(5.dp),
                color = ColorProvider(accent),
                backgroundColor = ColorProvider(colors.card),
            )
        }
    }

    /** The sentences of room_card.dart and room_arena.dart. */
    private fun WidgetScope.status(room: RaceRoom): String {
        val place = room.racers.indexOfFirst { it.isMe }
        val me = room.racers.getOrNull(place)
        val left = room.habits - (me?.done ?: 0)
        return when {
            !room.hasTasks -> string(R.string.widget_race_no_tasks)
            room.habits == 0 -> string(R.string.widget_race_rest_day)
            room.done >= room.goal -> string(R.string.widget_race_finished)
            room.done > 0 && place == 0 && room.racers.size > 1 ->
                string(R.string.widget_race_leading)
            room.done > 0 && me != null && place > 0 -> {
                val behind = room.racers[place - 1].points - me.points
                if (behind == 0) {
                    string(R.string.widget_race_level)
                } else {
                    string(R.string.widget_race_behind, behind, place)
                }
            }
            left <= 0 -> string(R.string.widget_race_done)
            else -> strings.resources.getQuantityString(R.plurals.widget_race_left, left, left)
        }
    }

    @Composable
    private fun WidgetScope.Ranking(room: RaceRoom, rows: Int) {
        room.racers.take(rows).forEachIndexed { i, racer ->
            Row(
                modifier = GlanceModifier.fillMaxWidth().height(26.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Label(
                    "${i + 1}",
                    13.sp,
                    colors.subtext,
                    GlanceModifier.width(20.dp),
                    FontWeight.Bold,
                )
                Label(
                    racer.name + if (racer.isMe) " (${string(R.string.widget_race_you)})" else "",
                    13.sp,
                    colors.text,
                    GlanceModifier.defaultWeight(),
                    if (racer.isMe) FontWeight.Bold else FontWeight.Normal,
                )
                Label("${racer.points} XP", 13.sp, colors.text, weight = FontWeight.Bold)
            }
        }
    }
}

class FriendsRaceWidgetReceiver : MiraWidgetReceiver() {
    override val glanceAppWidget: GlanceAppWidget = FriendsRaceWidget()
}

private val roomParam = ActionParameters.Key<Int>("room")

internal class NextRoomAction : ActionCallback {
    override suspend fun onAction(
        context: Context,
        glanceId: GlanceId,
        parameters: ActionParameters,
    ) {
        context.raceState().edit().putInt(SHOWN_ROOM, parameters[roomParam] ?: 0).commit()
        WidgetRevision.bump()
        FriendsRaceWidget().updateAll(context)
    }
}

/** RoomScene: you are always shown, the others by how far they got. */
private fun Scene.climbers(racers: List<Racer>, world: World) {
    val sorted = racers.sortedByDescending { it.progress }
    val shown = sorted.take(6).toMutableList()
    sorted.find { it.isMe }?.let { if (it !in shown) shown[shown.lastIndex] = it }
    val size = (h * .25f).coerceIn(22f, 36f)
    val trail = PathMeasure(trail(), false)
    val spots = mutableListOf<Float>()
    for (racer in shown) {
        val own = trail.length * (.3f + .7f * racer.progress)
        spots += if (spots.isEmpty()) own else min(own, spots.last() - size * .86f)
    }
    // Last in line first, so the leader stands in front.
    for (i in shown.indices.reversed()) {
        val at = FloatArray(2)
        trail.getPosTan(spots[i].coerceIn(0f, trail.length), at, null)
        climber(shown[i], at[0], max(at[1] - size * .52f, size / 2 + 2), size, world)
    }
    if (racers.size > shown.size) {
        canvas.drawCircle(w - 24, 24f, 14f, fill(0xD9FFFFFF.toInt()))
        canvas.drawText("+${racers.size - shown.size}", w - 24, 28.5f, letter(13f))
    }
}

private fun Scene.letter(size: Float) = fill(0xFF3A332C.toInt()).apply {
    textSize = size
    textAlign = Paint.Align.CENTER
    typeface = Typeface.DEFAULT_BOLD
}

private val avatarColors =
    listOf(0xFFE3A58D, 0xFFE5C57A, 0xFFA6C296, 0xFF95BCC6, 0xFFB7A6CB, 0xFFD79FAE)

private fun Scene.climber(racer: Racer, x: Float, y: Float, size: Float, world: World) {
    val ring = max(2f, size * .075f)
    canvas.drawCircle(x, y + 1.5f, size / 2 + .8f, fill(0x33201C18))
    canvas.drawCircle(x, y, size / 2, fill(if (racer.isMe) world.accent else -1))
    val r = size / 2 - ring
    val picture = picture(racer.avatar)
    if (picture != null) {
        val scale = 2 * r / min(picture.width, picture.height)
        val place = Matrix()
        place.setScale(scale, scale)
        place.postTranslate(x - picture.width * scale / 2, y - picture.height * scale / 2)
        val shader = BitmapShader(picture, Shader.TileMode.CLAMP, Shader.TileMode.CLAMP)
        shader.setLocalMatrix(place)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG)
        paint.shader = shader
        canvas.drawCircle(x, y, r, paint)
        return
    }
    val color = avatarColors[racer.uid.sumOf { it.code } % avatarColors.size].toInt()
    canvas.drawCircle(x, y, r, fill(color))
    val initial = racer.name.ifEmpty { "?" }.let { it.substring(0, it.offsetByCodePoints(0, 1)) }
    canvas.drawText(initial.uppercase(), x, y + r * .37f, letter(r * 1.04f))
}

/** A profile picture as the app saved it, read small: photos can be large. */
private fun picture(path: String): Bitmap? {
    if (path.isEmpty()) return null
    val options = BitmapFactory.Options()
    options.inJustDecodeBounds = true
    BitmapFactory.decodeFile(path, options)
    options.inSampleSize = max(1, min(options.outWidth, options.outHeight) / 96)
    options.inJustDecodeBounds = false
    return BitmapFactory.decodeFile(path, options)
}
