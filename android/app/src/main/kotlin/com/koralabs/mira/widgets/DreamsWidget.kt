package com.koralabs.mira.widgets

import android.content.Context
import android.content.SharedPreferences
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import androidx.compose.runtime.Composable
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.Image
import androidx.glance.ImageProvider
import androidx.glance.LocalSize
import androidx.glance.action.Action
import androidx.glance.action.clickable
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.GlanceAppWidgetManager
import androidx.glance.appwidget.SizeMode
import androidx.glance.appwidget.appWidgetBackground
import androidx.glance.appwidget.cornerRadius
import androidx.glance.appwidget.provideContent
import androidx.glance.layout.Alignment
import androidx.glance.layout.Box
import androidx.glance.layout.Column
import androidx.glance.layout.ContentScale
import androidx.glance.layout.Spacer
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.height
import androidx.glance.layout.padding
import androidx.glance.layout.width
import androidx.glance.text.FontWeight
import androidx.glance.text.TextAlign
import com.koralabs.mira.MainActivity
import com.koralabs.mira.R
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import es.antonborri.home_widget.actionStartActivity as openApp

/** One board as the app hands it over: its finished picture and its name. */
internal data class WidgetBoard(
    val id: String,
    val path: String,
    val title: String,
    val garden: Boolean,
)

/** The boards with a picture on this device, sky first, newest first. */
internal fun SharedPreferences.dreamBoards(): List<WidgetBoard> = try {
    val json = JSONArray(getString("flutter.dream_widget", null) ?: "[]")
    (0 until json.length()).mapNotNull { i ->
        val o = json.optJSONObject(i) ?: return@mapNotNull null
        val path = o.optString("path")
        if (path.isEmpty() || !File(path).exists()) return@mapNotNull null
        WidgetBoard(
            o.optString("id"),
            path,
            o.optString("title"),
            o.optString("space") == "garden",
        )
    }
} catch (e: Exception) {
    emptyList()
}

/** The picture at [path], decoded no wider than [target] pixels. */
internal fun boardPicture(path: String, target: Int): Bitmap? = try {
    val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
    BitmapFactory.decodeFile(path, bounds)
    var sample = 1
    while (bounds.outWidth / (sample * 2) >= target) sample *= 2
    val bitmap = BitmapFactory.decodeFile(
        path,
        BitmapFactory.Options().apply { inSampleSize = sample },
    )
    if (bitmap != null && bitmap.width > target) {
        Bitmap.createScaledBitmap(bitmap, target, bitmap.height * target / bitmap.width, true)
    } else {
        bitmap
    }
} catch (e: Exception) {
    null
}

/** The stored pick of one widget, written by the app (DreamWidgetData.pickKey). */
internal fun dreamPickKey(widgetId: Int) = "flutter.dream_widget_pick_$widgetId"

/**
 * One picture of the sky, the garden or their album and nothing else: the one
 * picked for this widget in the app, the newest board while none is. A tap
 * opens the app to pick another.
 */
class DreamsWidget : GlanceAppWidget() {
    override val sizeMode = SizeMode.Exact

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        val widgetId = GlanceAppWidgetManager(context).getAppWidgetId(id)
        provideContent { widgetScope().Content(widgetId) }
    }

    /** What this widget shows: its pick while it is there, else the newest. */
    private fun WidgetScope.shown(widgetId: Int): WidgetBoard? {
        val boards = prefs.dreamBoards()
        val pick = try {
            JSONObject(prefs.getString(dreamPickKey(widgetId), null) ?: "")
        } catch (e: Exception) {
            null
        }
        if (pick != null) {
            val path = pick.optString("path")
            if (path.isNotEmpty() && File(path).exists()) {
                return WidgetBoard(
                    pick.optString("source"),
                    path,
                    pick.optString("title"),
                    pick.optString("space") == "garden",
                )
            }
            // A board saved again has a new picture before the app says so.
            if (pick.optString("kind") == "board") {
                boards.firstOrNull { it.id == pick.optString("source") }?.let { return it }
            }
        }
        return boards.firstOrNull()
    }

    @Composable
    private fun WidgetScope.Content(widgetId: Int) {
        val shown = shown(widgetId)
        val pick = pickInApp(context, widgetId, shown?.garden == true)
        if (shown == null) {
            Box(
                modifier = GlanceModifier
                    .fillMaxSize()
                    .appWidgetBackground()
                    .rounded(colors.surface, 24.dp)
                    .clickable(pick),
            ) { Empty() }
            return
        }
        val size = LocalSize.current
        // The whole picture, as large as fits: nothing around it but the
        // home screen.
        val height = minOf(size.height, size.width * 16f / 9f)
        val width = height * 9f / 16f
        val target = (width.value * context.resources.displayMetrics.density)
            .toInt().coerceIn(160, 720)
        val picture = boardPicture(shown.path, target)
        Box(
            modifier = GlanceModifier.fillMaxSize().appWidgetBackground(),
            contentAlignment = Alignment.Center,
        ) {
            Box(
                modifier = GlanceModifier
                    .width(width)
                    .height(height)
                    .clickable(pick),
            ) {
                if (picture != null) {
                    Image(
                        provider = ImageProvider(picture),
                        contentDescription = shown.title,
                        contentScale = ContentScale.Crop,
                        modifier = GlanceModifier.fillMaxSize().cornerRadius(18.dp),
                    )
                } else {
                    Box(GlanceModifier.fillMaxSize().rounded(colors.card, 18.dp)) {}
                }
            }
        }
    }

    @Composable
    private fun WidgetScope.Empty() {
        Column(
            modifier = GlanceModifier.fillMaxSize().padding(16.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Label("🪁", 30.sp, colors.text, align = TextAlign.Center)
            Spacer(GlanceModifier.height(6.dp))
            Label(
                string(R.string.widget_dreams_empty),
                14.sp,
                colors.text,
                weight = FontWeight.Medium,
                align = TextAlign.Center,
            )
            Label(
                string(R.string.widget_dreams_empty_hint),
                12.sp,
                colors.accent,
                align = TextAlign.Center,
                maxLines = 2,
            )
        }
    }
}

/** Opens the app to pick what widget [widgetId] shows, on the sky or the garden. */
internal fun pickInApp(context: Context, widgetId: Int, garden: Boolean): Action =
    openApp<MainActivity>(
        context,
        Uri.parse("mira://dreams?widget=$widgetId&space=${if (garden) "garden" else "sky"}"),
    )

class DreamsWidgetReceiver : MiraWidgetReceiver() {
    override val glanceAppWidget: GlanceAppWidget = DreamsWidget()

    /** A removed widget's pick is of no use any more. */
    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        super.onDeleted(context, appWidgetIds)
        val prefs = context.flutterPrefs().edit()
        appWidgetIds.forEach { prefs.remove(dreamPickKey(it)) }
        prefs.apply()
    }
}
