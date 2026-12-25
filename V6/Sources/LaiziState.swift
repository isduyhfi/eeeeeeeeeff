import Foundation

struct LaiziState: Equatable {
    private(set) var indicator: MahjongTile?

    mutating func updateFromRevealedTile(_ tile: MahjongTile) {
        // Confirmed user rule: the revealed face itself is laizi.
        indicator = tile
    }

    func isLaizi(_ tile: MahjongTile) -> Bool {
        indicator == tile
    }

    mutating func resetForNewHand() {
        indicator = nil
    }
}
