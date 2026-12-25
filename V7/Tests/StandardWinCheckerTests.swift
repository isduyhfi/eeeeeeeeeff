import XCTest
@testable import YoujinMahjongAI

final class StandardWinCheckerTests: XCTestCase {
    func testStandardWinningHand() {
        let hand: [MahjongTile] = [
            .wan1,.wan2,.wan3, .wan4,.wan5,.wan6,
            .tong2,.tong3,.tong4, .tiao7,.tiao8,.tiao9,
            .zhong,.zhong
        ]
        XCTAssertTrue(StandardWinChecker().isStandardWinningHand(hand))
    }

    func testNonWinningHand() {
        let hand: [MahjongTile] = [
            .wan1,.wan2,.wan4, .wan4,.wan5,.wan6,
            .tong2,.tong3,.tong4, .tiao7,.tiao8,.tiao9,
            .zhong,.zhong
        ]
        XCTAssertFalse(StandardWinChecker().isStandardWinningHand(hand))
    }
}
