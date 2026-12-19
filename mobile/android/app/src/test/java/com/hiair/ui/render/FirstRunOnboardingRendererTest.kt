package com.hiair.ui.render

import org.junit.Assert.assertEquals
import org.junit.Test

class FirstRunOnboardingRendererTest {
    @Test
    fun resetStepForSession_startsAtAuthWhenLoggedOut() {
        FirstRunOnboardingRenderer.resetStepForSession(isLoggedIn = false)
        assertEquals(0, FirstRunOnboardingRenderer.currentStep)
    }

    @Test
    fun resetStepForSession_skipsAuthWhenLoggedIn() {
        FirstRunOnboardingRenderer.resetStepForSession(isLoggedIn = true)
        assertEquals(1, FirstRunOnboardingRenderer.currentStep)
    }

    @Test
    fun authStep_exposesSinglePrimaryCta() {
        FirstRunOnboardingRenderer.resetStepForSession(isLoggedIn = false)
        assertEquals(1, FirstRunOnboardingRenderer.primaryAuthButtonCountForStep(0))
        assertEquals(0, FirstRunOnboardingRenderer.primaryAuthButtonCountForStep(1))
    }

    @Test
    fun prepareStoreScreenshotAuth_staysOnAuthStep() {
        FirstRunOnboardingRenderer.prepareStoreScreenshotAuth()
        assertEquals(0, FirstRunOnboardingRenderer.currentStep)
    }

    @Test
    fun ageStepFollowsValueForLoggedInUsers() {
        FirstRunOnboardingRenderer.resetStepForSession(isLoggedIn = true)
        assertEquals(1, FirstRunOnboardingRenderer.currentStep)
    }
}
