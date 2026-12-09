import XCTest

/// Opt-in on-device checks using the installed account/session and live API.
/// No seeded auth, mocked API, account deletion, health-permission changes or purchases.
final class PhysicalActionDeliveryUITests: XCTestCase {
    func testExistingSessionPlannerAndCalendarCancel() throws {
        guard ProcessInfo.processInfo.environment["HIAIR_RUN_PHYSICAL_QA"] == "1" else {
            throw XCTSkip("Run explicitly against a physical signed candidate after production deploy")
        }
        continueAfterFailure = false
        let app = XCUIApplication(bundleIdentifier: "com.hiair.app")
        app.launch()
        let home = app.descendants(matching: .any)["tab.dashboard"].firstMatch
        XCTAssertTrue(home.waitForExistence(timeout: 30), "Existing session did not restore")
        for id in ["tab.planner", "tab.insights", "tab.symptoms", "tab.settings", "tab.planner"] {
            let tab = app.descendants(matching: .any)[id].firstMatch
            XCTAssertTrue(tab.waitForExistence(timeout: 10))
            tab.tap()
        }
        let time = app.descendants(matching: .any)["planner.action.time"].firstMatch
        let premiumLocked = app.descendants(matching: .any)["planner.action.premium_locked"].firstMatch
        for _ in 0..<10 {
            if time.exists && time.isHittable { break }
            if premiumLocked.exists { break }
            app.swipeUp()
        }
        if premiumLocked.exists {
            XCTFail("Action configuration is Premium-locked; restore entitlement before Action QA")
            return
        }
        XCTAssertTrue(time.waitForExistence(timeout: 30), "Missing live Action configuration")
        let calendar = app.buttons["planner.action.calendar"]
        for _ in 0..<10 {
            if calendar.exists && calendar.isHittable { break }
            app.swipeUp()
        }
        XCTAssertTrue(calendar.waitForExistence(timeout: 30), "No trusted Best Time / calendar action")
        calendar.tap()
        let cancel = app.buttons.matching(NSPredicate(format: "label IN %@", ["Cancel", "Отменить", "Отмена", "Cancelar", "Annulla", "Annuler"])).firstMatch
        XCTAssertTrue(cancel.waitForExistence(timeout: 10), "Native calendar editor not presented")
        cancel.tap()
        XCTAssertTrue(app.descendants(matching: .any)["tab.planner"].firstMatch.waitForExistence(timeout: 10))
    }
}


/// Real primary Insights response, not merely navigation or a spinner dismissal.
final class PhysicalRuntimePerformanceUITests: XCTestCase {
    func testPrimaryInsightsLoadsWithinEightSeconds() throws {
        guard ProcessInfo.processInfo.environment["HIAIR_RUN_PHYSICAL_QA"] == "1" else {
            throw XCTSkip("Opt-in physical Release/live-API check")
        }
        continueAfterFailure = false
        let app = XCUIApplication(bundleIdentifier:"com.hiair.app")
        app.launch()
        let tab = app.descendants(matching:.any)["tab.insights"].firstMatch
        XCTAssertTrue(tab.waitForExistence(timeout:30),"Existing session must restore")
        let started = Date()
        tab.tap()
        let primary = app.descendants(matching:.any)["insights.primary.ready"].firstMatch
        let premiumLocked = app.descendants(matching:.any)["insights.premium_locked"].firstMatch
        let loaded = primary.waitForExistence(timeout:max(0, 8 - Date().timeIntervalSince(started)))
        let seconds = Date().timeIntervalSince(started)
        if !loaded && premiumLocked.exists {
            XCTFail("Insights is Premium-locked; restore entitlement before paid Insights latency QA")
            return
        }
        XCTAssertTrue(loaded,"Primary live Insights did not load within the budget")
        XCTAssertLessThanOrEqual(seconds,8,"Includes native tab-tap overhead; server/client timings are in diagnostics")
        print("Primary physical Insights observed in \(String(format:"%.2f",seconds)) seconds")
    }
}

/// Explicit restore of the owner's existing Sandbox purchase. No new purchase.
final class PhysicalRestoreDeliveryUITests: XCTestCase {
    func testExistingSandboxPurchaseRestoresThroughBackend() throws {
        guard ProcessInfo.processInfo.environment["HIAIR_RUN_PHYSICAL_QA"] == "1" else {
            throw XCTSkip("Opt-in physical Release/live-API check")
        }
        continueAfterFailure = false
        let app = XCUIApplication(bundleIdentifier: "com.hiair.app")
        app.launch()
        let tab = app.descendants(matching: .any)["tab.settings"].firstMatch
        XCTAssertTrue(tab.waitForExistence(timeout: 30))
        tab.tap()
        let restore = app.buttons["settings.restore_purchases"]
        for _ in 0..<20 {
            if restore.exists && restore.isHittable { break }
            app.swipeUp()
        }
        XCTAssertTrue(restore.waitForExistence(timeout: 10))
        XCTAssertTrue(restore.isEnabled)
        restore.tap()
        XCTAssertTrue(app.descendants(matching: .any)["settings.restore.success"].firstMatch
            .waitForExistence(timeout: 20), "Backend did not confirm Premium restoration")
    }
}
