package com.hiair.ui.design

import com.hiair.ui.DashboardViewModel
import com.hiair.ui.planner.DailyPlannerViewModel
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class HiAirRiskDisplayTest {
    @Test
    fun knownLevelsKeepCanonicalScoresAndMoodKeys() {
        assertEquals(20, HiAirRiskDisplay.scoreOrNull("low"))
        assertEquals(45, HiAirRiskDisplay.scoreOrNull("moderate"))
        assertEquals(45, HiAirRiskDisplay.scoreOrNull("medium"))
        assertEquals(70, HiAirRiskDisplay.scoreOrNull("high"))
        assertEquals(90, HiAirRiskDisplay.scoreOrNull("very_high"))
        assertEquals("dashboard.mood.calm", HiAirRiskDisplay.moodKey("low"))
        assertEquals("dashboard.mood.aware", HiAirRiskDisplay.moodKey("moderate"))
        assertEquals("dashboard.mood.cautious", HiAirRiskDisplay.moodKey("high"))
        assertEquals("dashboard.mood.protective", HiAirRiskDisplay.moodKey("very high"))
    }

    @Test
    fun unknownTokensStayUnavailableAndAreNeverCalmOrModerate() {
        for (token in listOf("", "unknown", "garbage", "error", "unavailable")) {
            assertNull(HiAirRiskDisplay.scoreOrNull(token))
            assertEquals("hazards.level.unavailable", HiAirRiskDisplay.moodKey(token))
            assertEquals("Unavailable", HiAirRiskDisplay.moodLabel(token, "en"))
            assertEquals("Нет данных", HiAirRiskDisplay.moodLabel(token, "ru"))
            assertFalse(HiAirRiskDisplay.moodLabel(token, "en").equals("Calm", ignoreCase = true))
            assertFalse(HiAirRiskDisplay.moodLabel(token, "en").equals("Aware", ignoreCase = true))
        }
        assertNull(DashboardViewModel.scoreForLevel(""))
        assertNull(DashboardViewModel.scoreForLevel("garbage"))
        assertEquals(0, DailyPlannerViewModel.riskScoreFor("unknown"))
    }

    @Test
    fun plannerParseDoesNotLabelUnknownHourlyRiskAsCalm() {
        val raw = """
            {
              "profileId": "profile-1",
              "timezone": "UTC",
              "hourlyRisk": [{"hour": "2026-07-15T08:00:00+00:00", "overallRisk": "unknown"}],
              "safeWindows": [],
              "ventilationWindows": [],
              "forecastAvailable": true
            }
        """.trimIndent()
        val state = DailyPlannerViewModel.parsePlan(raw, "en")
        assertEquals(1, state.hourly.size)
        assertTrue(state.hourly[0].contains("Unavailable"))
        assertFalse(state.hourly[0].contains("Calm"))
        assertEquals(listOf("unknown"), state.hourlyRiskLevels)
        assertEquals(0, state.currentRiskScore)
    }

    @Test
    fun dashboardParseDoesNotInventModerateScoreForUnknownLevel() {
        val raw = """
            {
              "profileId": "profile-1",
              "assessedAt": "2026-07-15T08:00:00+02:00",
              "freshness": "live",
              "environmental": {
                "lat": 41.39,
                "lon": 2.17,
                "temperature": 24.0,
                "source": "live",
                "timestamp": "2026-07-15T08:00:00+02:00",
                "timezone": "Europe/Madrid"
              },
              "risk": {
                "overallRisk": "unknown",
                "heatRisk": "unknown",
                "airRisk": "unknown",
                "outdoorRisk": "unknown",
                "indoorVentilationRisk": "unknown",
                "safeWindows": [],
                "recommendationFlags": [],
                "reasonCodes": []
              },
              "recommendation": {"headline": "Wait", "summary": "ok", "actions": []},
              "explanation": "ok",
              "explanationSource": "engine"
            }
        """.trimIndent()
        val state = DashboardViewModel.parseCurrentRisk(raw, "en")
        assertEquals("unknown", state.riskLevel)
        assertNull(state.riskScore)
        assertEquals("Unavailable", HiAirRiskDisplay.moodLabel(state.riskLevel ?: "", "en"))
    }
}
