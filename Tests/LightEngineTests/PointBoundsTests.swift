import XCTest
@testable import LightEngine

final class PointBoundsTests: XCTestCase {
    func testBounds() {
        let b = PointBounds.bounds(xs: [0, 4], ys: [1, 3], zs: [-2, 2])
        XCTAssertEqual(b, Bounds3(minX: 0, minY: 1, minZ: -2, maxX: 4, maxY: 3, maxZ: 2))
        XCTAssertEqual(PointBounds.center(try XCTUnwrap(b)), [2, 2, 0])
        XCTAssertEqual(PointBounds.largestSize(try XCTUnwrap(b)), 4)
    }

    func testEdges() {
        let one = try? XCTUnwrap(PointBounds.bounds(xs: [1], ys: [2], zs: [3]))
        XCTAssertEqual(one, Bounds3(minX: 1, minY: 2, minZ: 3, maxX: 1, maxY: 2, maxZ: 3))
        XCTAssertEqual(PointBounds.largestSize(Bounds3(minX: 1, minY: 2, minZ: 3, maxX: 1, maxY: 2, maxZ: 3)), 0)
        XCTAssertNil(PointBounds.bounds(xs: [], ys: [], zs: []))
        XCTAssertNil(PointBounds.bounds(xs: [1, 2], ys: [1], zs: [1]))
    }
}
