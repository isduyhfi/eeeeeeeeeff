import Foundation

enum RuleFeature: String, CaseIterable {
    case standardFourMeldOnePair
    case sevenPairs
    case laiziSubstitution
    case laiziDiscardAllowed
    case kongReplacement
    case localYoujinScoring
}

struct RuleCapabilities {
    /// Only mark a feature enabled after the real table rules are confirmed
    /// and its implementation has passing tests.
    var enabled: Set<RuleFeature> = [.standardFourMeldOnePair]

    func supports(_ feature: RuleFeature) -> Bool {
        enabled.contains(feature)
    }
}
