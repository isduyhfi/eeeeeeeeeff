import XCTest
@testable import YoujinMahjongAI

final class HandStateValidatorTests: XCTestCase {
    func testThirteenTileHandWithoutMelds() {
        let hand: [MahjongTile] = [.wan1,.wan2,.wan3,.wan4,.wan5,.wan6,
                                  .tong1,.tong2,.tong3,.tiao1,.tiao2,.tiao3,.zhong]
        XCTAssertTrue(HandStateValidator().validate(concealedTiles: hand, exposedMeldCount: 0).isPlausible)
    }

    func testImpossibleDuplicateCount() {
        let hand: [MahjongTile] = [.zhong,.zhong,.zhong,.zhong,.zhong,
                                  .wan1,.wan2,.wan3,.wan4,.wan5,.wan6,.wan7,.wan8]
        XCTAssertFalse(HandStateValidator().validate(concealedTiles: hand, exposedMeldCount: 0).isPlausible)
    }
}
