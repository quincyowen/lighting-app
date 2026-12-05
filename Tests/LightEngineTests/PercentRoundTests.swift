import XCTest
@testable import LightEngine

final class PercentRoundTests: XCTestCase {
    func testPercent() {
        XCTAssertEqual(PercentRound.percent(0.5), 50)
        XCTAssertEqual(PercentRound.percent(0.004), 0)
        XCTAssertEqual(PercentRound.percent(0.005), 1)
    }

    func testClamp() {
        XCTAssertEqual(PercentRound.percent(2), 100)
        XCTAssertEqual(PercentRound.percent(-1), 0)
    }
}
