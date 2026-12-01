import XCTest
@testable import LightEngine

final class ColorWheelMatchTests: XCTestCase {
    let wheel: [[Double]] = [[1, 1, 1], [1, 0, 0], [0, 0, 1], [1, 0.5, 0], [0, 1, 0]]

    func testDistance() {
        XCTAssertEqual(ColorWheelMatch.distance([1, 0, 0], [0, 0, 0]), (2.5).squareRoot(), accuracy: 1e-12)
        XCTAssertEqual(ColorWheelMatch.distance([0, 0, 1], [0, 0, 0]), 3.squareRoot(), accuracy: 1e-12)
        XCTAssertEqual(ColorWheelMatch.distance([0, 1, 0], [0, 0, 0]), 2, accuracy: 1e-12)
        XCTAssertEqual(ColorWheelMatch.distance([0, 1], [0, 0, 0]), .infinity)
    }

    func testNearest() {
        XCTAssertEqual(ColorWheelMatch.nearest(target: [0.9, 0.1, 0.1], slots: wheel, maxDistance: 10), 1)
        XCTAssertEqual(ColorWheelMatch.nearest(target: [1, 0.6, 0.1], slots: wheel, maxDistance: 10), 3)
        XCTAssertEqual(ColorWheelMatch.nearest(target: [0.9, 0.9, 1], slots: wheel, maxDistance: 10), 0)
        XCTAssertNil(ColorWheelMatch.nearest(target: [0.5, 0, 0.5], slots: wheel, maxDistance: 0.5))
        XCTAssertEqual(ColorWheelMatch.nearest(target: [1, 0, 0], slots: [[1, 0], [1, 0, 0], [1, 0, 0]], maxDistance: 0), 1)
        XCTAssertNil(ColorWheelMatch.nearest(target: [1, 0, 0], slots: [[1, 0]], maxDistance: 10))
        XCTAssertNil(ColorWheelMatch.nearest(target: [1, 0], slots: wheel, maxDistance: 10))
    }
}
