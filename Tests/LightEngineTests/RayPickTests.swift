import XCTest
@testable import LightEngine

final class RayPickTests: XCTestCase {
    func testDistance() {
        XCTAssertEqual(try XCTUnwrap(RayPick.distance(point: [0, 1, 5], origin: [0, 0, 0], direction: [0, 0, 1])), 1, accuracy: 1e-9)
        XCTAssertEqual(try XCTUnwrap(RayPick.distance(point: [0, 0, -3], origin: [0, 0, 0], direction: [0, 0, 2])), 3, accuracy: 1e-9)
        XCTAssertEqual(try XCTUnwrap(RayPick.distance(point: [3, 4, 0], origin: [0, 0, 0], direction: [1, 0, 0])), 4, accuracy: 1e-9)
        XCTAssertNil(RayPick.distance(point: [0, 0, 1], origin: [0, 0, 0], direction: [0, 0, 0]))
        XCTAssertNil(RayPick.distance(point: [0, 0], origin: [0, 0, 0], direction: [0, 0, 1]))
    }

    func testPick() {
        let o = [0.0, 0, 0], d = [0.0, 0, 1]
        XCTAssertEqual(RayPick.pick(points: [[0, 0.5, 5], [0, 0.2, 9], [3, 0, 4]], origin: o, direction: d, radius: 1), 1)
        XCTAssertEqual(RayPick.pick(points: [[0, 0.2, 9], [0, 0.2, 3]], origin: o, direction: d, radius: 1), 1)
        XCTAssertEqual(RayPick.pick(points: [[1], [0, 0, 2]], origin: o, direction: d, radius: 1), 1)
        XCTAssertNil(RayPick.pick(points: [[0, 0, -1]], origin: o, direction: d, radius: 5))
        XCTAssertNil(RayPick.pick(points: [[5, 0, 5]], origin: o, direction: d, radius: 1))
        XCTAssertNil(RayPick.pick(points: [[0, 0, 5]], origin: o, direction: [0, 0, 0], radius: 1))
    }
}
