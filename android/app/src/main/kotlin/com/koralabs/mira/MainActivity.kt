package com.koralabs.mira

import android.content.Context
import android.content.SharedPreferences
import com.koralabs.mira.widgets.PendingTicks
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

import androidx.activity.enableEdgeToEdge
import androidx.core.view.WindowCompat

class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        // Aligns the Window to be edge-to-edge
        enableEdgeToEdge()
        WindowCompat.setDecorFitsSystemWindows(window, false)
        super.onCreate(savedInstanceState)
    }
    private val CHANNEL = "com.koralabs.mira/timer_actions"
    private var sharedPrefs: SharedPreferences? = null
    private var methodChannel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        sharedPrefs = getSharedPreferences("timer_actions", Context.MODE_PRIVATE)
        
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        
        // Ticks made on the home screen widgets, collected by HomeWidgetService
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.koralabs.mira/home_widgets"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getPendingTicks" -> result.success(PendingTicks.all(applicationContext))
                "confirmTicks" -> {
                    val ticks = call.arguments<Map<String, Int>>() ?: emptyMap()
                    PendingTicks.confirm(applicationContext, ticks)
                    result.success(null)
                }
                // After picking what a widget shows, back to the home screen
                "moveToBack" -> {
                    moveTaskToBack(true)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.koralabs.mira/sound_preview"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "play" -> SoundPreview.play(applicationContext, call.arguments<String>())
                "stop" -> SoundPreview.stop()
                else -> return@setMethodCallHandler result.notImplemented()
            }
            result.success(null)
        }

        // Check for pending actions when app starts
        checkPendingActions()
    }

    override fun onResume() {
        super.onResume()
        checkPendingActions()
    }

    private fun checkPendingActions() {
        val prefs = sharedPrefs ?: return
        val action = prefs.getString("last_action", null)
        
        if (action != null) {
            // Clear the action
            prefs.edit().remove("last_action").apply()
            
            // Send to Flutter
            methodChannel?.invokeMethod("timerAction", action)
        }
    }
}

