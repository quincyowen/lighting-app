import XCTest
@testable import LightEngine

final class FlashGuardTests: XCTestCase {
    func testWindows() {
        XCTAssertTrue(FlashGuard.isSafe([0, 0.4, 0.8, 1.2, 1.6], maxPerSecond: 3))
        XCTAssertFalse(FlashGuard.isSafe([0, 0.3, 0.6, 0.9], maxPerSecond: 3))
        XCTAssertTrue(FlashGuard.isSafe([0, 0.3, 0.6, 1.0], maxPerSecond: 3))
        XCTAssertEqual(FlashGuard.firstViolation([2.1, 0, 2.5, 2.2, 2.3], maxPerSecond: 3), 2.1)
        XCTAssertNil(FlashGuard.firstViolation([], maxPerSecond: 0))
        XCTAssertEqual(FlashGuard.firstViolation([4], maxPerSecond: -1), 4)
    }

    func testRate() {
        XCTAssertEqual(FlashGuard.safeRate(10, maxPerSecond: 3), 3)
        XCTAssertEqual(FlashGuard.safeRate(2.5, maxPerSecond: 3), 2.5)
        XCTAssertEqual(FlashGuard.safeRate(-1, maxPerSecond: 3), 0)
    }
}
