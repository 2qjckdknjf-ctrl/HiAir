package com.hiair.ui.design

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class HiAirFreshnessDisplayTest {
    @Test
    fun knownFreshnessTokensKeepHonestCaptions() {
        assertEquals("planner.freshness.live", HiAirFreshnessDisplay.plannerCaptionKey("live"))
        assertEquals("planner.freshness.cached", HiAirFreshnessDisplay.plannerCaptionKey("CACHED"))
        assertEquals("planner.freshness.stale", HiAirFreshnessDisplay.plannerCaptionKey(" stale "))
        assertEquals("Forecast updated", HiAirFreshnessDisplay.plannerCaption("live", "en"))
        assertEquals("Showing a cached forecast", HiAirFreshnessDisplay.plannerCaption("cached", "en"))
        assertTrue(HiAirFreshnessDisplay.isLive("live"))
    }

    @Test
    fun sampleAndUnknownFreshnessAreNeverLabeledLive() {
        for (token in listOf("sample", "estimated", "mock", "unknown", "openmeteo", "provider")) {
            val key = HiAirFreshnessDisplay.plannerCaptionKey(token)
            assertTrue(key == "dashboard.source_estimated" || key == "dashboard.metric.unavailable")
            assertFalse(HiAirFreshnessDisplay.plannerCaption(token, "en").equals("Forecast updated", ignoreCase = true))
            assertFalse(HiAirFreshnessDisplay.isLive(token))
            assertFalse(
                HiAirFreshnessDisplay.dashboardLabelKey(token)
                    .orEmpty()
                    .contains("live", ignoreCase = true),
            )
        }
        assertEquals("dashboard.source_estimated", HiAirFreshnessDisplay.plannerCaptionKey("sample"))
        assertEquals("dashboard.metric.unavailable", HiAirFreshnessDisplay.plannerCaptionKey("unknown"))
        assertEquals("Unavailable", HiAirFreshnessDisplay.plannerCaption("unknown", "en"))
        assertEquals("Estimated from nearby data", HiAirFreshnessDisplay.plannerCaption("sample", "en"))
    }

    @Test
    fun missingFreshnessStaysUnlabeled() {
        assertNull(HiAirFreshnessDisplay.plannerCaptionKey(null))
        assertNull(HiAirFreshnessDisplay.plannerCaptionKey(""))
        assertNull(HiAirFreshnessDisplay.plannerCaptionKey("   "))
        assertEquals("", HiAirFreshnessDisplay.plannerCaption(null, "en"))
        assertNull(HiAirFreshnessDisplay.dashboardLabelKey(null))
        assertFalse(HiAirFreshnessDisplay.isLive(null))
    }

    @Test
    fun forecastDerivedSourcesStayDistinctFromFreshnessAndMissingMetrics() {
        for (source in listOf("forecast", "derived")) {
            val key = HiAirFreshnessDisplay.dashboardSourceKey(source)
            assertEquals("dashboard.source_estimated", key)
            assertFalse(key == "dashboard.metric.unavailable")
            assertFalse(key.contains("live", ignoreCase = true))
            assertFalse(HiAirFreshnessDisplay.isLive(source))
            assertFalse(
                HiAirFreshnessDisplay.plannerCaption(source, "en")
                    .equals("Forecast updated", ignoreCase = true),
            )
        }
        assertEquals("dashboard.source_live", HiAirFreshnessDisplay.dashboardSourceKey("live"))
        assertEquals("dashboard.source_cached", HiAirFreshnessDisplay.dashboardSourceKey("cached"))
        assertEquals("dashboard.source_estimated", HiAirFreshnessDisplay.dashboardSourceKey("stale"))
        assertEquals("planner.freshness.stale", HiAirFreshnessDisplay.dashboardLabelKey("stale"))
        assertEquals("dashboard.source_estimated", HiAirFreshnessDisplay.dashboardLabelKey("forecast"))
        assertNull(HiAirFreshnessDisplay.dashboardLabelKey(null))
        assertEquals("Unavailable", HiAirFreshnessDisplay.metricCaption(null, "Unavailable"))
    }

    @Test
    fun missingMetricCaptionDoesNotBecomeLive() {
        assertEquals("Unavailable", HiAirFreshnessDisplay.metricCaption(null, "Unavailable"))
        assertEquals("Unavailable", HiAirFreshnessDisplay.metricCaption("  ", "Unavailable"))
        assertEquals("PM2.5 8 µg/m³", HiAirFreshnessDisplay.metricCaption("PM2.5 8 µg/m³", "Unavailable"))
        assertFalse(
            HiAirFreshnessDisplay.metricCaption(null, "Unavailable")
                .equals("Live conditions", ignoreCase = true),
        )
    }
}
