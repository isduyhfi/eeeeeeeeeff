import Foundation

enum MeldKind: String, Codable {
    case chow, pung, kong
}

struct ExposedMeld: Codable, Equatable {
    let kind: MeldKind
    let tiles: [MahjongTile]
}

struct PlayerBoardState: Codable {
    var concealedHand: [MahjongTile] = []
    var discards: [MahjongTile] = []
    var exposedMelds: [ExposedMeld] = []
    var hasDeclaredWin: Bool = false
}

struct TableBoardState: Codable {
    var laiziFace: MahjongTile?
    var players: [PlayerBoardState] = Array(repeating: PlayerBoardState(), count: 4)
    var currentTurn: Int?
    var lastUpdated: Date = .now
    var requiresHumanConfirmation: Bool = true
}
