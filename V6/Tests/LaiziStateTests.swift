import XCTest
@testable import YoujinMahjongAI

final class LaiziStateTests: XCTestCase {
    func testRevealedFaceIsLaizi() {
        var state = LaiziState()
        state.updateFromRevealedTile(.zhong)
        XCTAssertTrue(state.isLaizi(.zhong))
        XCTAssertFalse(state.isLaizi(.fa))
    }

    func testNewHandClearsLaizi() {
        var state = LaiziState()
        state.updateFromRevealedTile(.wan5)
        state.resetForNewHand()
        XCTAssertFalse(state.isLaizi(.wan5))
    }
}
