import XCTest
@testable import LightEngine

final class RangeRemapTests: XCTestCase {
func testRemap() {
        XCTAssertEqual(RangeRemap.remap(63.5, fromLow: 0, fromHigh: 127, toLow: 0.1, toHigh: 0.9, clamp: true), 0.5, accuracy: 1e-9)
        XCTAssertEqual(RangeRemap.remap(5, fromLow: 0, fromHigh: 10, toLow: 100, toHigh: 0, clamp: true), 50, accuracy: 1e-9)
    }

    func testClampAndDegenerate() {
        XCTAssertEqual(RangeRemap.remap(20, fromLow: 0, fromHigh: 10, toLow: 0, toHigh: 1, clamp: true), 1, accuracy: 1e-9)
        XCTAssertEqual(RangeRemap.remap(20, fromLow: 0, fromHigh: 10, toLow: 0, toHigh: 1, clamp: false), 2, accuracy: 1e-9)
        XCTAssertEqual(RangeRemap.remap(3, fromLow: 5, fromHigh: 5, toLow: 7, toHigh: 9, clamp: true), 7)
    }
}
