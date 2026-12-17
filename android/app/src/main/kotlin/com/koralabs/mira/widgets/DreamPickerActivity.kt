package com.koralabs.mira.widgets

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import com.koralabs.mira.MainActivity
import es.antonborri.home_widget.HomeWidgetLaunchIntent

/**
 * What the widget of the sky and the garden shows is picked in the app. When
 * the widget is placed, and from the launcher's customize, this only passes
 * on to it: the widget stays, showing the newest board until the pick.
 */
class DreamPickerActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val widgetId = intent.getIntExtra(
            AppWidgetManager.EXTRA_APPWIDGET_ID,
            AppWidgetManager.INVALID_APPWIDGET_ID,
        )
        if (widgetId != AppWidgetManager.INVALID_APPWIDGET_ID) {
            setResult(
                RESULT_OK,
                Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId),
            )
            startActivity(
                Intent(this, MainActivity::class.java)
                    .setAction(HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION)
                    .setData(Uri.parse("mira://dreams?widget=$widgetId"))
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            )
        }
        finish()
    }
}
