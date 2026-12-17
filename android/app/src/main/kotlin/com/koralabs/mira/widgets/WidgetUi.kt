package com.koralabs.mira.widgets

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.os.Build
import android.net.Uri
import android.os.SystemClock
import androidx.annotation.DrawableRes
import androidx.compose.runtime.Composable
import androidx.compose.runtime.mutableLongStateOf
import androidx.compose.runtime.remember
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.compositeOver
import androidx.compose.ui.graphics.luminance
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.TextUnit
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.ColorFilter
import androidx.glance.GlanceModifier
import androidx.glance.Image
import androidx.glance.ImageProvider
import androidx.glance.LocalContext
import androidx.glance.LocalSize
import androidx.glance.action.Action
import androidx.glance.action.clickable
import androidx.glance.appwidget.GlanceAppWidgetReceiver
import androidx.glance.appwidget.appWidgetBackground
import androidx.glance.appwidget.cornerRadius
import androidx.glance.background
import androidx.glance.layout.Alignment
import androidx.glance.layout.Box
import androidx.glance.layout.Column
import androidx.glance.layout.ContentScale
import androidx.glance.layout.Row
import androidx.glance.layout.Spacer
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.fillMaxWidth
import androidx.glance.layout.height
import androidx.glance.layout.padding
import androidx.glance.layout.size
import androidx.glance.layout.width
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextAlign
import es.antonborri.home_widget.actionStartActivity as openApp
import androidx.glance.text.TextStyle
import androidx.glance.unit.ColorProvider
import com.koralabs.mira.MainActivity
import com.koralabs.mira.R
import java.time.LocalDate
import java.time.LocalTime

/** The app's neutral surfaces with the chosen theme as accent (theme_variations.dart). */
internal class WidgetColors(prefs: SharedPreferences) {
    val isDark = prefs.getString("flutter.theme_is_dark", "false") == "true"
    val surface = if (isDark) Color(0xFF181A19) else Color(0xFFFFFFFF)
    val card = if (isDark) Color(0xFF242725) else Color(0xFFF2F2EF)
    val text = if (isDark) Color(0xFFE6E6E3) else Color(0xFF1B1C1A)
    val subtext = if (isDark) Color(0xFFA3A7A2) else Color(0xFF6B6F69)
    val outline = if (isDark) Color(0xFF64748B) else Color(0xFF94A3B8)
    /** For what is there but not filled. */
    val faint = if (isDark) Color(0xFF3B403D) else Color(0xFFDADFE5)
    val income = if (isDark) Color(0xFF7CC48A) else Color(0xFF2E7D46)
    val expense = if (isDark) Color(0xFFE8938A) else Color(0xFFB94A3E)

    val accent: Color = run {
        val primary = try {
            Color(
                android.graphics.Color.parseColor(
                    prefs.getString("flutter.theme_primary_color", null)
                )
            )
        } catch (e: Exception) {
            Color(0xFF5B6B4F)
        }
        // The seed colours are too dark to read on the dark surface.
        if (isDark) Color.White.copy(alpha = 0.4f).compositeOver(primary) else primary
    }

    /** The soft tint of a habit's own colour behind its row, as on the today page. */
    fun tint(color: Color, strength: Float = if (isDark) 0.22f else 0.12f): Color =
        color.copy(alpha = strength).compositeOver(card)

    companion object {
        fun on(color: Color): Color = if (color.luminance() < 0.5f) Color.White else Color.Black
    }
}

/** What every widget needs to draw itself, read afresh on each update. */
internal class WidgetScope(val context: Context, val prefs: SharedPreferences) {
    val strings: Context = context.withAppLanguage(prefs)
    val colors = WidgetColors(prefs)
    val today: LocalDate = LocalDate.now()
    val hour: Float = LocalTime.now().let { it.hour + it.minute / 60f }
    val world = World.ofTheme(stored("theme_primary_color"))
    val habits by lazy { HabitWidgetData(context, prefs, today) }

    fun string(id: Int, vararg args: Any): String = strings.getString(id, *args)

    /** The app stores all widget values as strings, numbers and booleans too. */
    fun stored(key: String): String = prefs.getString("flutter.$key", null).orEmpty()
}

/**
 * When the stored data last changed. Glance keeps a drawn widget alive for a
 * while and does not draw it again on an update unless something it read has
 * changed, and it cannot see changes in plain preferences.
 */
internal object WidgetRevision {
    private val state = mutableLongStateOf(0)
    val current: Long get() = state.longValue
    fun bump() {
        state.longValue = SystemClock.elapsedRealtimeNanos()
    }
}

/** Draws from the app's latest data whenever the app asks for an update. */
abstract class MiraWidgetReceiver : GlanceAppWidgetReceiver() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        WidgetRevision.bump()
        super.onUpdate(context, appWidgetManager, appWidgetIds)
    }
}

@Composable
internal fun widgetScope(): WidgetScope {
    val revision = WidgetRevision.current
    val context = LocalContext.current
    return remember(revision, LocalDate.now()) { WidgetScope(context, context.flutterPrefs()) }
}

/** Rounded corners, also before Android 12 where Glance ignores them. */
internal fun GlanceModifier.rounded(color: Color, radius: Dp): GlanceModifier =
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
        background(color).cornerRadius(radius)
    } else {
        background(
            ImageProvider(
                when {
                    radius >= 24.dp -> R.drawable.widget_round_24
                    radius >= 18.dp -> R.drawable.widget_round_18
                    else -> R.drawable.widget_round_12
                }
            ),
            ContentScale.FillBounds,
            ColorFilter.tint(ColorProvider(color)),
        )
    }

/** Opens [page] of Mira, such as "mood"; Flutter goes there on its own. */
@Composable
internal fun openPage(page: String): Action =
    openApp<MainActivity>(LocalContext.current, Uri.parse("mira://$page"))

/** The widget itself: one rounded surface that opens [page] of the app. */
@Composable
internal fun WidgetSurface(
    color: Color,
    page: String,
    padding: Dp = 14.dp,
    content: @Composable () -> Unit,
) {
    Box(
        modifier = GlanceModifier
            .fillMaxSize()
            .appWidgetBackground()
            .rounded(color, 24.dp)
            .clickable(openPage(page))
            .padding(padding),
        content = content,
    )
}

/** A landscape over the full width of the widget, drawn again when [key] changes. */
@Composable
internal fun WidgetScope.Picture(
    height: Float,
    key: Any?,
    roundBottom: Boolean = true,
    draw: Scene.() -> Unit,
) {
    val width = LocalSize.current.width.value
    val picture = remember(this, width, height, key) {
        drawScene(context, width, height, roundBottom, draw)
    }
    Image(
        provider = ImageProvider(picture),
        contentDescription = null,
        modifier = GlanceModifier.fillMaxWidth().height(height.dp),
        contentScale = ContentScale.FillBounds,
    )
}

@Composable
internal fun Label(
    text: String,
    size: TextUnit,
    color: Color,
    modifier: GlanceModifier = GlanceModifier,
    weight: FontWeight = FontWeight.Normal,
    align: TextAlign = TextAlign.Start,
    maxLines: Int = 1,
) {
    Text(
        text = text,
        modifier = modifier,
        maxLines = maxLines,
        style = TextStyle(
            fontSize = size,
            fontWeight = weight,
            color = ColorProvider(color),
            textAlign = align,
        ),
    )
}

@Composable
internal fun Icon(
    @DrawableRes icon: Int,
    size: Dp,
    color: Color?,
    description: String? = null,
) {
    Image(
        provider = ImageProvider(icon),
        contentDescription = description,
        colorFilter = color?.let { ColorFilter.tint(ColorProvider(it)) },
        modifier = GlanceModifier.size(size),
    )
}

@Composable
internal fun EmojiBadge(emoji: String, color: Color, size: Dp) {
    Box(
        modifier = GlanceModifier.size(size).background(
            ImageProvider(R.drawable.widget_circle),
            ContentScale.FillBounds,
            ColorFilter.tint(ColorProvider(color)),
        ),
        contentAlignment = Alignment.Center,
    ) {
        Text(text = emoji, style = TextStyle(fontSize = (size.value * 0.48f).sp))
    }
}

/**
 * The round check mark of the today page. Habits that cannot simply be ticked
 * show what they need instead, and open the app.
 */
@Composable
internal fun WidgetScope.CheckMark(habit: WidgetHabit, size: Dp = 28.dp) {
    val color = Color(habit.color)
    val action =
        if (habit.canTick) tickHabit(habit, today) else openPage("habits")
    Box(
        modifier = GlanceModifier.size(size + 16.dp).clickable(action),
        contentAlignment = Alignment.Center,
    ) {
        if (habit.isDone) {
            Icon(R.drawable.widget_circle, size, Color.White)
            Icon(
                R.drawable.widget_check,
                size * 0.64f,
                // A light habit colour would vanish on the white circle.
                if (color.luminance() < 0.5f) color else Color(0xFF3B3A3F),
                string(
                    if (habit.canTick) R.string.widget_untick else R.string.widget_done,
                    habit.title,
                ),
            )
        } else if (habit.canTick) {
            Icon(
                R.drawable.widget_ring,
                size,
                colors.outline,
                string(R.string.widget_tick, habit.title),
            )
        } else {
            Icon(
                when (habit.type) {
                    "timer" -> R.drawable.widget_timer
                    "numerical" -> R.drawable.widget_add
                    "subtasks" -> R.drawable.widget_checklist
                    else -> R.drawable.widget_chevron
                },
                size * 0.76f,
                colors.subtext,
                string(R.string.widget_open, habit.title),
            )
        }
    }
}

/** Second line of a habit: its room, how far it is, and its streak. */
private fun WidgetScope.subtitle(habit: WidgetHabit): String {
    val progress = when (habit.type) {
        "subtasks" -> string(R.string.widget_subtasks, habit.progress, habit.target)
        "numerical", "timer" -> {
            val unit = habit.unit.ifEmpty {
                if (habit.type == "timer") string(R.string.widget_minutes) else ""
            }
            "${habit.progress} / ${habit.target} $unit".trim()
        }
        else -> null
    }
    val streak = habit.streak.takeIf { it > 0 }?.let { "🔥 $it" }
    return listOfNotNull(habit.room?.ifEmpty { null }, progress, streak).joinToString("  ·  ")
}

/** A habit as the soft coloured pill of the today page; filled once it is done. */
@Composable
internal fun WidgetScope.HabitPill(habit: WidgetHabit) {
    val color = Color(habit.color)
    val background = if (habit.isDone) color else colors.tint(color)
    val onDone = WidgetColors.on(color)
    Row(
        modifier = GlanceModifier
            .fillMaxWidth()
            .rounded(background, 18.dp)
            .padding(start = 10.dp, top = 3.dp, end = 2.dp, bottom = 3.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        EmojiBadge(
            habit.emoji,
            (if (habit.isDone) Color.White.copy(alpha = 0.28f) else color.copy(alpha = 0.16f))
                .compositeOver(background),
            32.dp,
        )
        Spacer(GlanceModifier.width(10.dp))
        Column(modifier = GlanceModifier.defaultWeight()) {
            Label(
                habit.title,
                14.sp,
                if (habit.isDone) onDone else colors.text,
                weight = FontWeight.Medium,
            )
            val subtitle = subtitle(habit)
            if (subtitle.isNotEmpty()) {
                Label(
                    subtitle,
                    11.sp,
                    if (habit.isDone) onDone.copy(alpha = 0.85f) else colors.subtext,
                )
            }
        }
        CheckMark(habit)
    }
}
