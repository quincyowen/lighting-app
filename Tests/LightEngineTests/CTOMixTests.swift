import XCTest
@testable import LightEngine

final class CTOMixTests: XCTestCase {
    func testCTO() {
        XCTAssertEqual(CTOMix.amount(target: 4300, base: 5600, full: 3200), 0.4031, accuracy: 1e-4)
        XCTAssertEqual(CTOMix.amount(target: 3200, base: 5600, full: 3200), 1, accuracy: 1e-9)
        XCTAssertEqual(CTOMix.amount(target: 6500, base: 5600, full: 3200), 0)
        XCTAssertEqual(CTOMix.amount(target: 2000, base: 5600, full: 3200), 1)
    }

    func testCTBAndBadInput() {
        XCTAssertEqual(CTOMix.amount(target: 4300, base: 3200, full: 5600), 0.5969, accuracy: 1e-4)
        XCTAssertEqual(CTOMix.amount(target: 4300, base: 3200, full: 3200), 0)
        XCTAssertEqual(CTOMix.amount(target: 0, base: 3200, full: 5600), 0)
    }
}
