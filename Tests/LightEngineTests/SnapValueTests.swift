import XCTest
@testable import LightEngine

final class SnapValueTests: XCTestCase {
    func testStep() {
        XCTAssertEqual(SnapValue.step(0.12, step: 0.25), 0)
        XCTAssertEqual(SnapValue.step(0.125, step: 0.25), 0.25)
        XCTAssertEqual(SnapValue.step(0.62, step: 0.25), 0.5)
        XCTAssertEqual(SnapValue.step(7, step: 5, origin: 1), 6)
        XCTAssertEqual(SnapValue.step(0.33, step: 0), 0.33)
    }

    func testNearest() {
        XCTAssertEqual(SnapValue.nearest(0.4, options: [0, 0.5, 1]), 0.5)
        XCTAssertEqual(SnapValue.nearest(0.25, options: [0, 0.5]), 0)
        XCTAssertNil(SnapValue.nearest(1, options: []))
    }
}
