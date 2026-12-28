package com.hiair.ui.design

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Test

class HiAirLocationDisplayTest {
    @Test
    fun namedPlaceIsShownAsIs() {
        assertEquals(
            "Castelldefels",
            HiAirLocationDisplay.localityLabel("Castelldefels", true, "en"),
        )
        assertEquals(
            "Barcelona",
            HiAirLocationDisplay.localityLabel("  Barcelona  ", false, "en"),
        )
    }

    @Test
    fun missingPlaceWithCoordinatesStaysResolvingNotAKnownArea() {
        val label = HiAirLocationDisplay.localityLabel(null, true, "en")
        assertEquals("Finding your place…", label)
        assertFalse(label.equals("Your area", ignoreCase = true))
        assertFalse(label.contains("Barcelona", ignoreCase = true))
        assertEquals("Определяем место…", HiAirLocationDisplay.localityLabel("  ", true, "ru"))
        assertEquals("Buscando tu lugar…", HiAirLocationDisplay.localityLabel(null, true, "es"))
    }

    @Test
    fun missingPlaceWithoutCoordinatesStaysUnknown() {
        assertEquals("Location not set", HiAirLocationDisplay.localityLabel(null, false, "en"))
        assertEquals("Место не указано", HiAirLocationDisplay.localityLabel("", false, "ru"))
        assertEquals("Lieu non défini", HiAirLocationDisplay.localityLabel("   ", false, "fr"))
    }
}
