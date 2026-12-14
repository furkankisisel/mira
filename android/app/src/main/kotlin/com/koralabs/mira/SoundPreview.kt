package com.koralabs.mira

import android.content.Context
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.net.Uri

/** Plays a notification sound once, for the settings screen. */
object SoundPreview {
    private var player: MediaPlayer? = null

    /** [file] is a name in res/raw; null plays the phone's own sound. */
    fun play(context: Context, file: String?) {
        stop()
        val uri = if (file == null) {
            RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
        } else {
            Uri.parse("android.resource://${context.packageName}/raw/$file")
        } ?: return
        val next = MediaPlayer()
        player = next
        try {
            next.setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build()
            )
            next.setDataSource(context, uri)
            next.setOnCompletionListener { if (player === it) stop() }
            next.setOnPreparedListener { it.start() }
            next.prepareAsync()
        } catch (e: Exception) {
            stop()
        }
    }

    fun stop() {
        player?.release()
        player = null
    }
}
