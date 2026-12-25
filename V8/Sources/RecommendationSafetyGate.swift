import Foundation

enum RecommendationStatus {
    case readyForRuleEngine
    case needsHumanReview(reasons: [String])
    case unsupportedRule(reason: String)
}

struct RecommendationSafetyGate {
    func status(handIsConfirmed: Bool,
                boardIsConfirmed: Bool,
                ruleSetIsVerified: Bool,
                hasTrainedRecognitionModel: Bool) -> RecommendationStatus {
        var reasons: [String] = []
        if !handIsConfirmed { reasons.append("手牌识别未确认") }
        if !boardIsConfirmed { reasons.append("桌面牌局状态未确认") }
        if !hasTrainedRecognitionModel { reasons.append("专用识牌模型尚未训练验证") }
        if !reasons.isEmpty { return .needsHumanReview(reasons: reasons) }
        guard ruleSetIsVerified else {
            return .unsupportedRule(reason: "游金地方规则尚未完整确认")
        }
        return .readyForRuleEngine
    }
}
