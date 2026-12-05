import XCTest
@testable import LightEngine

final class MidpointValueTests: XCTestCase {
    func testMidpoint() {
        XCTAssertEqual(MidpointValue.midpoint(0, 1), 0.5)
        XCTAssertEqual(MidpointValue.midpoint(0.2, 0.4), 0.3, accuracy: 1e-9)
    }

    func testOutsideUnitRange() {
        XCTAssertEqual(MidpointValue.midpoint(-1, 3), 1)
        XCTAssertEqual(MidpointValue.midpoint(5, 5), 5)
    }
}
