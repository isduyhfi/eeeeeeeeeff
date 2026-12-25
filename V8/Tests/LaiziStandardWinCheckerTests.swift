import XCTest
@testable import YoujinMahjongAI

final class LaiziStandardWinCheckerTests: XCTestCase {
    func testWildcardCompletesStandardHand() {
        let hand: [MahjongTile] = [
            .wan1,.wan2,.wan3, .wan4,.wan5,.wan6,
            .tong2,.tong3,.tong4, .tiao7,.tiao8,
            .zhong,.zhong,.zhong
        ]
        // When zhong is designated laizi, all three copies are wildcards;
        // this hand is a structural test only, not a local scoring claim.
        XCTAssertTrue(LaiziStandardWinChecker().isWinning(hand, laizi: .zhong))
    }
    func testLaiziCanCompleteSequenceBeforeFirstNaturalTile() {
        let hand: [MahjongTile] = [
            .wan1, .wan2, .wan3,
            .tong1, .tong2, .tong3,
            .tiao1, .tiao2, .tiao3,
            .zhong, .zhong,
            .wan8, .wan9, .bai
        ]
        // bai is the wildcard and fills wan7 to complete 7-8-9.
        XCTAssertTrue(LaiziStandardWinChecker().isWinning(hand, laizi: .bai))
    }

}
