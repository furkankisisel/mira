package com.koralabs.mira.widgets

import android.content.Context
import android.content.SharedPreferences
import android.content.res.Configuration
import java.util.Locale

/** Codes of SupportedLanguage in lib/core/language_manager.dart. */
private val supportedLanguages = setOf(
    "tr", "en", "de", "fr", "es", "it", "pt", "ru", "ja", "ko", "zh", "ar", "hi", "nl"
)

/**
 * Context whose string resources follow the language chosen in the app, which can
 * differ from the phone language. Mirrors LanguageManager on the Dart side,
 * including its fallback to Turkish for unsupported languages. The widgets have
 * Turkish and English texts only, so every other language gets English, with
 * English plural rules.
 */
internal fun Context.withAppLanguage(prefs: SharedPreferences): Context {
    val code = if (prefs.getBoolean("flutter.is_system_language", true)) {
        resources.configuration.locales[0].language
    } else {
        prefs.getString("flutter.selected_language", null)
    }
    val language = if (code == "tr" || code !in supportedLanguages) "tr" else "en"
    val config = Configuration(resources.configuration)
    config.setLocale(Locale.forLanguageTag(language))
    return createConfigurationContext(config)
}
