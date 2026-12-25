import XCTest
@testable import YoujinMahjongAI

final class MahjongSolverTests: XCTestCase {
    func testFindsStructuralWaitsForThirteenTiles() {
        let hand: [MahjongTile] = [
            .wan1, .wan2, .wan3,
            .wan4, .wan5, .wan6,
            .tong7, .tong8, .tong9,
            .tiao2, .tiao2,
            .tiao4, .tiao5
        ]
        let waits = MahjongSolver().waitingTiles(for: hand, laizi: nil)
        XCTAssertTrue(waits.contains(.tiao3))
        XCTAssertTrue(waits.contains(.tiao6))
    }

    func testRejectsMoreThanFourCopies() {
        let hand: [MahjongTile] = Array(repeating: .zhong, count: 5) +
            [.wan1, .wan2, .wan3, .wan4, .wan5, .wan6, .tong1, .tong2]
        XCTAssertTrue(MahjongSolver().waitingTiles(for: hand, laizi: .zhong).isEmpty)
    }
}
