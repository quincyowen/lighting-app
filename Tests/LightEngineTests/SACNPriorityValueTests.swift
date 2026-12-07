import XCTest
@testable import LightEngine

final class SACNPriorityValueTests: XCTestCase {
    func testDefaultAndInRange() {
        XCTAssertEqual(SACNPriorityValue.value(nil), 100)
        XCTAssertEqual(SACNPriorityValue.value(150), 150)
        XCTAssertEqual(SACNPriorityValue.value(0), 0)
    }

    func testClamped() {
        XCTAssertEqual(SACNPriorityValue.value(250), 200)
        XCTAssertEqual(SACNPriorityValue.value(-5), 0)
    }
}
