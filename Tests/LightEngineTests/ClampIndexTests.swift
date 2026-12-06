import XCTest
@testable import LightEngine

final class ClampIndexTests: XCTestCase {
    func testClamp() {
        XCTAssertEqual(ClampIndex.clamp(3, count: 10), 3)
        XCTAssertEqual(ClampIndex.clamp(-4, count: 10), 0)
        XCTAssertEqual(ClampIndex.clamp(25, count: 10), 9)
        XCTAssertEqual(ClampIndex.clamp(0, count: 1), 0)
    }

    func testEmpty() {
        XCTAssertNil(ClampIndex.clamp(0, count: 0))
        XCTAssertNil(ClampIndex.clamp(2, count: -1))
    }
}
