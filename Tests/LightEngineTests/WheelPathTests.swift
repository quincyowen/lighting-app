import XCTest
@testable import LightEngine

final class WheelPathTests: XCTestCase {
    func testLinearWheel() {
        XCTAssertEqual(WheelPath.path(from: 1, to: 4, slots: 8, continuous: false), [1, 2, 3, 4])
        XCTAssertEqual(WheelPath.path(from: 6, to: 1, slots: 8, continuous: false), [6, 5, 4, 3, 2, 1])
        XCTAssertEqual(WheelPath.passes(from: 6, to: 1, slots: 8, continuous: false), [5, 4, 3, 2])
    }

    func testContinuousWheel() {
        XCTAssertEqual(WheelPath.path(from: 6, to: 1, slots: 8, continuous: true), [6, 7, 0, 1])
        XCTAssertEqual(WheelPath.path(from: 1, to: 6, slots: 8, continuous: true), [1, 0, 7, 6])
        XCTAssertEqual(WheelPath.path(from: 0, to: 4, slots: 8, continuous: true), [0, 1, 2, 3, 4])
        XCTAssertEqual(WheelPath.passes(from: 2, to: 3, slots: 8, continuous: true), [])
    }

    func testEdges() {
        XCTAssertEqual(WheelPath.path(from: 3, to: 3, slots: 8, continuous: true), [3])
        XCTAssertEqual(WheelPath.path(from: 8, to: 1, slots: 8, continuous: true), [])
        XCTAssertEqual(WheelPath.path(from: 0, to: 0, slots: 0, continuous: false), [])
    }
}
