import XCTest
@testable import HiAir

final class HiAirRiskDisplayTests: XCTestCase {
    func testKnownLevelsKeepCanonicalScoresAndSpectrumLabels() {
        XCTAssertEqual(HiAirRiskDisplay.score(for: "low"), 20)
        XCTAssertEqual(HiAirRiskDisplay.score(for: "moderate"), 45)
        XCTAssertEqual(HiAirRiskDisplay.score(for: "high"), 70)
        XCTAssertEqual(HiAirRiskDisplay.score(for: "very_high"), 90)
        XCTAssertEqual(HiAirRiskDisplay.spectrumLabel(for: "low", lang: "en"), "Low")
        XCTAssertEqual(HiAirRiskDisplay.spectrumLabel(for: "moderate", lang: "en"), "Moderate")
        XCTAssertEqual(HiAirRiskDisplay.spectrumLabel(for: "high", lang: "ru"), "Высокий")
    }

    func testUnknownTokensStayUnavailableAndAreNeverModerate() {
        for token in ["", "unknown", "garbage", "error", "unavailable"] {
            XCTAssertNil(HiAirRiskDisplay.score(for: token))
            XCTAssertEqual(HiAirRiskDisplay.spectrumLabel(for: token, lang: "en"), "unavailable")
            XCTAssertEqual(HiAirRiskDisplay.spectrumLabel(for: token, lang: "ru"), "нет данных")
            XCTAssertNotEqual(HiAirRiskDisplay.spectrumLabel(for: token, lang: "en"), "Moderate")
            XCTAssertEqual(HiAirStatusLevel(riskLevel: token), .unavailable)
            XCTAssertNotEqual(HiAirStatusLevel(riskLevel: token), .moderate)
        }
    }

    func testUnavailableStatusDoesNotReuseModerateRiskToken() {
        XCTAssertEqual(HiAirStatusLevel.unavailable.riskToken, "unavailable")
        XCTAssertEqual(HiAirStatusLevel(riskLevel: "low"), .good)
        XCTAssertEqual(HiAirStatusLevel(riskLevel: "moderate"), .moderate)
    }

    func testUnknownOrbAccentStaysNeutralAndModerateKeepsViolet() {
        let moderate = HiAirRiskStyle.orbLevelAccent(for: "moderate")
        XCTAssertEqual(moderate, HiAirColors.Spectrum.violet)
        XCTAssertEqual(HiAirRiskStyle.orbLevelAccent(for: "medium"), HiAirColors.Spectrum.violet)
        XCTAssertEqual(HiAirRiskStyle.orbLevelAccent(for: "low"), HiAirColors.Spectrum.cyan)
        XCTAssertEqual(HiAirRiskStyle.orbLevelAccent(for: "high"), HiAirColors.Risk.high)
        XCTAssertEqual(HiAirRiskStyle.orbLevelAccent(for: "very_high"), HiAirColors.Spectrum.magenta)

        for token in ["", "unknown", "garbage", "error", "unavailable"] {
            let accent = HiAirRiskStyle.orbLevelAccent(for: token)
            XCTAssertEqual(accent, HiAirColors.Text.secondary)
            XCTAssertEqual(accent, HiAirStatusLevel.unavailable.color)
            XCTAssertEqual(accent, HiAirRiskStyle.color(for: token))
            XCTAssertNotEqual(accent, HiAirColors.Spectrum.violet)
            XCTAssertNotEqual(accent, moderate)
        }
    }
}
