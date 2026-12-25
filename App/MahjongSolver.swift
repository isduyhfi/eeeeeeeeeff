import Foundation

struct DiscardAnalysis: Identifiable {
    let discardedTile: MahjongTile
    let waitingTiles: [MahjongTile]
    var id: String { discardedTile.rawValue }
}

/// A transparent structural checker for the standard 4-meld + 1-pair hand.
/// It does not model local Youjin scoring, seven pairs, flowers, exposed melds,
/// danger from opponents, or tile availability from hidden information.
struct MahjongSolver {
    private let winChecker = LaiziStandardWinChecker()

    func waitingTiles(for thirteenTileHand: [MahjongTile], laizi: MahjongTile?) -> [MahjongTile] {
        guard thirteenTileHand.count == 13 else { return [] }
        guard !hasImpossibleTileCount(thirteenTileHand) else { return [] }
        return MahjongTile.allCases.filter { candidate in
            winChecker.isWinning(thirteenTileHand + [candidate], laizi: laizi)
        }
    }

    func discardAnalyses(for fourteenTileHand: [MahjongTile], laizi: MahjongTile?) -> [DiscardAnalysis] {
        guard fourteenTileHand.count == 14, !hasImpossibleTileCount(fourteenTileHand) else { return [] }
        let distinctTiles = Array(Set(fourteenTileHand)).sorted { $0.rawValue < $1.rawValue }
        return distinctTiles.map { discard in
            var remainder = fourteenTileHand
            guard let index = remainder.firstIndex(of: discard) else {
                return DiscardAnalysis(discardedTile: discard, waitingTiles: [])
            }
            remainder.remove(at: index)
            return DiscardAnalysis(
                discardedTile: discard,
                waitingTiles: waitingTiles(for: remainder, laizi: laizi)
            )
        }.sorted {
            if $0.waitingTiles.count != $1.waitingTiles.count {
                return $0.waitingTiles.count > $1.waitingTiles.count
            }
            return $0.discardedTile.rawValue < $1.discardedTile.rawValue
        }
    }

    private func hasImpossibleTileCount(_ tiles: [MahjongTile]) -> Bool {
        Dictionary(grouping: tiles, by: { $0 }).values.contains { $0.count > 4 }
    }
}
