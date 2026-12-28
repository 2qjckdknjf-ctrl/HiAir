import Foundation

/// User-facing risk labels and scores.
/// Unknown or missing tokens stay unavailable; they are never rewritten as low or moderate.
enum HiAirRiskDisplay {
    static func normalized(_ risk: String) -> String {
        risk.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    static func score(for risk: String) -> Int? {
        switch normalized(risk) {
        case "low":
            return 20
        case "moderate", "medium":
            return 45
        case "high":
            return 70
        case "very_high", "very high":
            return 90
        default:
            return nil
        }
    }

    static func spectrumCopyKey(for risk: String) -> String? {
        switch normalized(risk) {
        case "low":
            return "spectrum.low"
        case "moderate", "medium":
            return "spectrum.moderate"
        case "high":
            return "spectrum.high"
        case "very_high", "very high":
            return "spectrum.very_high"
        default:
            return nil
        }
    }

    static func spectrumLabel(for risk: String, lang: String) -> String {
        if let key = spectrumCopyKey(for: risk) {
            return HiAirDeepGlassCopy.t(key, lang: lang)
        }
        return HiAirL10n.t("hazard.level.unavailable", lang: lang)
    }
}
