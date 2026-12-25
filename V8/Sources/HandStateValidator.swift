import Foundation

struct HandStateValidation {
    let isPlausible: Bool
    let warnings: [String]
}

struct HandStateValidator {
    func validate(concealedTiles: [MahjongTile], exposedMeldCount: Int) -> HandStateValidation {
        guard (0...4).contains(exposedMeldCount) else {
            return HandStateValidation(isPlausible: false, warnings: ["副露组数超出范围"])
        }
        let expected13 = 13 - exposedMeldCount * 3
        let expected14 = expected13 + 1
        guard concealedTiles.count == expected13 || concealedTiles.count == expected14 else {
            return HandStateValidation(
                isPlausible: false,
                warnings: ["手牌张数为\(concealedTiles.count)，按副露组数\(exposedMeldCount)预期为\(expected13)或\(expected14)张"]
            )
        }
        var warnings: [String] = []
        let counts = Dictionary(grouping: concealedTiles, by: { $0 }).mapValues(\.count)
        if counts.values.contains(where: { $0 > 4 }) {
            warnings.append("同一牌面超过四张，请检查识别结果")
        }
        return HandStateValidation(isPlausible: warnings.isEmpty, warnings: warnings)
    }
}
