package com.hiair.ui.design

import com.hiair.ui.i18n.AndroidL10n

/**
 * Honest location chip copy.
 * A missing place name is never rewritten as a known area.
 */
object HiAirLocationDisplay {
    fun localityLabel(placeName: String?, hasValidLocation: Boolean, preferredLanguage: String): String {
        val trimmed = placeName?.trim().orEmpty()
        if (trimmed.isNotEmpty()) {
            return trimmed
        }
        return if (hasValidLocation) {
            AndroidL10n.t("location.resolving", preferredLanguage)
        } else {
            AndroidL10n.t("location.unknown", preferredLanguage)
        }
    }
}
