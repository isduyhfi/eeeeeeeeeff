import Foundation

struct VisibleTileCounter {
    /// Counts only explicitly confirmed visible tiles. Unknown/occluded tiles
    /// must not be added to this list.
    func remainingCopies(of tile: MahjongTile,
                         confirmedVisibleTiles: [MahjongTile],
                         copiesPerTile: Int = 4) -> Int {
        let seen = confirmedVisibleTiles.filter { $0 == tile }.count
        return max(0, copiesPerTile - seen)
    }

    func counts(confirmedVisibleTiles: [MahjongTile]) -> [MahjongTile: Int] {
        var result: [MahjongTile: Int] = [:]
        for tile in confirmedVisibleTiles { result[tile, default: 0] += 1 }
        return result
    }
}
