import Foundation

/// Checks only the conventional 4 melds + 1 pair structure.
/// No laizi substitution, seven pairs, flowers, or local variant rules.
struct StandardWinChecker {
    func isStandardWinningHand(_ tiles: [MahjongTile]) -> Bool {
        guard tiles.count == 14 else { return false }
        var counts = Dictionary(uniqueKeysWithValues: MahjongTile.allCases.map { ($0, 0) })
        for tile in tiles { counts[tile, default: 0] += 1 }

        for pairTile in MahjongTile.allCases where counts[pairTile, default: 0] >= 2 {
            var remaining = counts
            remaining[pairTile, default: 0] -= 2
            if canFormMelds(&remaining) { return true }
        }
        return false
    }

    private func canFormMelds(_ counts: inout [MahjongTile: Int]) -> Bool {
        guard let first = MahjongTile.allCases.first(where: { counts[$0, default: 0] > 0 }) else {
            return true
        }

        // Try a triplet.
        if counts[first, default: 0] >= 3 {
            counts[first, default: 0] -= 3
            if canFormMelds(&counts) { return true }
            counts[first, default: 0] += 3
        }

        // Try a suited sequence; honor tiles cannot form sequences.
        if let next = suitedSuccessor(of: first, offset: 1),
           let third = suitedSuccessor(of: first, offset: 2),
           counts[first, default: 0] > 0,
           counts[next, default: 0] > 0,
           counts[third, default: 0] > 0 {
            counts[first, default: 0] -= 1
            counts[next, default: 0] -= 1
            counts[third, default: 0] -= 1
            if canFormMelds(&counts) { return true }
            counts[first, default: 0] += 1
            counts[next, default: 0] += 1
            counts[third, default: 0] += 1
        }
        return false
    }

    private func suitedSuccessor(of tile: MahjongTile, offset: Int) -> MahjongTile? {
        let groups: [[MahjongTile]] = [
            [.wan1,.wan2,.wan3,.wan4,.wan5,.wan6,.wan7,.wan8,.wan9],
            [.tong1,.tong2,.tong3,.tong4,.tong5,.tong6,.tong7,.tong8,.tong9],
            [.tiao1,.tiao2,.tiao3,.tiao4,.tiao5,.tiao6,.tiao7,.tiao8,.tiao9]
        ]
        for group in groups {
            if let index = group.firstIndex(of: tile), index + offset < group.count {
                return group[index + offset]
            }
        }
        return nil
    }
}
