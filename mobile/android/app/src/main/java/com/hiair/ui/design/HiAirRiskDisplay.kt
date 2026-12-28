package com.hiair.ui.design

import com.hiair.ui.i18n.AndroidL10n

/**
 * User-facing risk labels and scores.
 * Unknown or missing tokens stay unavailable; they are never rewritten as low or moderate.
 */
object HiAirRiskDisplay {
    fun normalized(risk: String): String = risk.trim().lowercase()

    fun scoreOrNull(risk: String): Int? {
        return when (normalized(risk)) {
            "low" -> 20
            "moderate", "medium" -> 45
            "high" -> 70
            "very_high", "very high" -> 90
            else -> null
        }
    }

    fun moodKey(risk: String): String {
        return when (normalized(risk)) {
            "low" -> "dashboard.mood.calm"
            "moderate", "medium" -> "dashboard.mood.aware"
            "high" -> "dashboard.mood.cautious"
            "very_high", "very high" -> "dashboard.mood.protective"
            else -> "hazards.level.unavailable"
        }
    }

    fun moodLabel(risk: String, preferredLanguage: String): String {
        return AndroidL10n.t(moodKey(risk), preferredLanguage)
    }
}
