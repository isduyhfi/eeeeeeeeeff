import Foundation

/// Standard 4 melds + 1 pair checker with the configured laizi face as a wildcard.
/// It intentionally does not implement seven pairs or local Youjin special rules.
struct LaiziStandardWinChecker {
    func isWinning(_ tiles: [MahjongTile], laizi: MahjongTile?) -> Bool {
        guard tiles.count == 14 else { return false }

        let allTiles = MahjongTile.allCases
        let tileIndex = Dictionary(uniqueKeysWithValues: allTiles.enumerated().map { ($1, $0) })
        var counts = Array(repeating: 0, count: allTiles.count)
        var wildcards = 0

        for tile in tiles {
            if tile == laizi {
                wildcards += 1
            } else if let index = tileIndex[tile] {
                counts[index] += 1
                if counts[index] > 4 { return false }
            }
        }

        var memo: [String: Bool] = [:]
        // Try every possible pair, including pairs completed partly or wholly by laizi.
        for pairIndex in counts.indices {
            let maximumNatural = min(2, counts[pairIndex])
            for naturalUsed in 0...maximumNatural {
                let wildNeeded = 2 - naturalUsed
                guard wildNeeded <= wildcards else { continue }
                var remaining = counts
                remaining[pairIndex] -= naturalUsed
                if canMakeMelds(remaining, wildcards: wildcards - wildNeeded, memo: &memo) {
                    return true
                }
            }
        }
        return false
    }

    private func canMakeMelds(_ counts: [Int],
                              wildcards: Int,
                              memo: inout [String: Bool]) -> Bool {
        let key = counts.map(String.init).joined(separator: ",") + "|" + String(wildcards)
        if let cached = memo[key] { return cached }

        guard let firstIndex = counts.firstIndex(where: { $0 > 0 }) else {
            let result = wildcards >= 0 && wildcards % 3 == 0
            memo[key] = result
            return result
        }

        // A triplet containing the first remaining natural tile. Try all natural/wild splits.
        let maximumNatural = min(3, counts[firstIndex])
        for naturalUsed in 1...maximumNatural {
            let wildNeeded = 3 - naturalUsed
            guard wildNeeded <= wildcards else { continue }
            var remaining = counts
            remaining[firstIndex] -= naturalUsed
            if canMakeMelds(remaining, wildcards: wildcards - wildNeeded, memo: &memo) {
                memo[key] = true
                return true
            }
        }

        // A sequence may contain the first tile in position 1, 2, or 3.
        // Explore both natural-tile and wildcard use for the other two positions;
        // this avoids missing hands such as 7-8-9 when only 8 and 9 are natural.
        for sequence in sequencesContaining(tileIndex: firstIndex) {
            if completeSequence(sequence,
                                position: 0,
                                requiredNaturalIndex: firstIndex,
                                counts: counts,
                                wildcardsUsed: 0,
                                wildcardsAvailable: wildcards,
                                memo: &memo) {
                memo[key] = true
                return true
            }
        }

        memo[key] = false
        return false
    }

    private func completeSequence(_ sequence: [Int],
                                  position: Int,
                                  requiredNaturalIndex: Int,
                                  counts: [Int],
                                  wildcardsUsed: Int,
                                  wildcardsAvailable: Int,
                                  memo: inout [String: Bool]) -> Bool {
        if position == sequence.count {
            guard wildcardsUsed <= wildcardsAvailable else { return false }
            return canMakeMelds(counts,
                                wildcards: wildcardsAvailable - wildcardsUsed,
                                memo: &memo)
        }

        let index = sequence[position]
        if index == requiredNaturalIndex {
            guard counts[index] > 0 else { return false }
            var remaining = counts
            remaining[index] -= 1
            return completeSequence(sequence,
                                    position: position + 1,
                                    requiredNaturalIndex: requiredNaturalIndex,
                                    counts: remaining,
                                    wildcardsUsed: wildcardsUsed,
                                    wildcardsAvailable: wildcardsAvailable,
                                    memo: &memo)
        }

        // Branch A: consume a natural copy if one exists.
        if counts[index] > 0 {
            var remaining = counts
            remaining[index] -= 1
            if completeSequence(sequence,
                                position: position + 1,
                                requiredNaturalIndex: requiredNaturalIndex,
                                counts: remaining,
                                wildcardsUsed: wildcardsUsed,
                                wildcardsAvailable: wildcardsAvailable,
                                memo: &memo) {
                return true
            }
        }

        // Branch B: use a wildcard for this sequence slot.
        guard wildcardsUsed < wildcardsAvailable else { return false }
        return completeSequence(sequence,
                                position: position + 1,
                                requiredNaturalIndex: requiredNaturalIndex,
                                counts: counts,
                                wildcardsUsed: wildcardsUsed + 1,
                                wildcardsAvailable: wildcardsAvailable,
                                memo: &memo)
    }

    private func sequencesContaining(tileIndex: Int) -> [[Int]] {
        // MahjongTile.allCases is declared in three nine-tile suits followed by honors.
        let suitRanges = [0...8, 9...17, 18...26]
        for range in suitRanges where range.contains(tileIndex) {
            let localIndex = tileIndex - range.lowerBound
            let firstStart = max(0, localIndex - 2)
            let lastStart = min(localIndex, 6)
            guard firstStart <= lastStart else { return [] }
            return (firstStart...lastStart).map { start in
                [range.lowerBound + start,
                 range.lowerBound + start + 1,
                 range.lowerBound + start + 2]
            }
        }
        return []
    }
}
