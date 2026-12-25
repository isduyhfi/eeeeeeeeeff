import Foundation

enum HandAnalysisResult {
    case invalidTileCount
    case needsManualReview
    case awaitingFullRuleEngine
}

struct HandAnalyzer {
    /// Safe placeholder: does not claim a win or discard recommendation without
    /// complete, verified game rules and a tested solver.
    func analyze(tiles: [MahjongTile], rules: YoujinRuleConfig) -> HandAnalysisResult {
        guard tiles.count == 13 || tiles.count == 14 else { return .invalidTileCount }
        if rules.laiziFace == nil { return .needsManualReview }
        return .awaitingFullRuleEngine
    }
}
