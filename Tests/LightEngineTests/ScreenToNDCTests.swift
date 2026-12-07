import XCTest
@testable import LightEngine

final class ScreenToNDCTests: XCTestCase {
    func testCorners() {
        XCTAssertEqual(ScreenToNDC.ndc(x: 0, y: 0, width: 200, height: 100), [-1, 1])
        XCTAssertEqual(ScreenToNDC.ndc(x: 200, y: 100, width: 200, height: 100), [1, -1])
        XCTAssertEqual(ScreenToNDC.ndc(x: 100, y: 50, width: 200, height: 100), [0, 0])
        XCTAssertEqual(ScreenToNDC.ndc(x: 50, y: 25, width: 200, height: 100), [-0.5, 0.5])
    }

    func testBadSize() {
        XCTAssertNil(ScreenToNDC.ndc(x: 1, y: 1, width: 0, height: 100))
        XCTAssertNil(ScreenToNDC.ndc(x: 1, y: 1, width: 100, height: -1))
    }
}
