import Foundation

enum MahjongTile: String, CaseIterable, Codable {
    case wan1, wan2, wan3, wan4, wan5, wan6, wan7, wan8, wan9
    case tong1, tong2, tong3, tong4, tong5, tong6, tong7, tong8, tong9
    case tiao1, tiao2, tiao3, tiao4, tiao5, tiao6, tiao7, tiao8, tiao9
    case dong, nan, xi, bei, zhong, fa, bai
}

struct YoujinRuleConfig: Codable {
    /// The face revealed after the Hongzhong replacement draw is the laizi face.
    var laiziFace: MahjongTile?
    var sameFaceCopiesAreAllLaizi: Bool = true

    func isLaizi(_ tile: MahjongTile) -> Bool {
        guard let laiziFace else { return false }
        return tile == laiziFace
    }
}

struct MahjongHand {
    var tiles: [MahjongTile]
    var rules: YoujinRuleConfig
}
