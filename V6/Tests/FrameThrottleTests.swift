import XCTest
@testable import YoujinMahjongAI

final class FrameThrottleTests: XCTestCase {
    func testThrottleAcceptsFirstAndLaterFrame() {
        var gate = FrameThrottle(minimumInterval: 0.5)
        let t0 = Date(timeIntervalSince1970: 100)
        XCTAssertTrue(gate.shouldAccept(t0))
        XCTAssertFalse(gate.shouldAccept(t0.addingTimeInterval(0.2)))
        XCTAssertTrue(gate.shouldAccept(t0.addingTimeInterval(0.6)))
    }
}
