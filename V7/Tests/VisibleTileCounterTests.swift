import XCTest
@testable import YoujinMahjongAI

final class VisibleTileCounterTests: XCTestCase {
    func testRemainingCopiesUsesOnlyConfirmedTiles() {
        let visible: [MahjongTile] = [.wan1,.wan1,.wan1,.zhong,.fa]
        XCTAssertEqual(VisibleTileCounter().remainingCopies(of: .wan1, confirmedVisibleTiles: visible), 1)
        XCTAssertEqual(VisibleTileCounter().remainingCopies(of: .bai, confirmedVisibleTiles: visible), 4)
    }
}
