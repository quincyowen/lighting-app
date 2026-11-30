import XCTest
@testable import LightEngine

final class GamutClampTests: XCTestCase {
    private let unit: [[Double]] = [[0, 0], [1, 0], [0, 1]]

    func testInside() {
        XCTAssertTrue(GamutClamp.inside([0.25, 0.25], triangle: unit))
        XCTAssertTrue(GamutClamp.inside([0.5, 0], triangle: unit))
        XCTAssertFalse(GamutClamp.inside([1, 1], triangle: unit))
        XCTAssertTrue(GamutClamp.inside([0.3127, 0.329], triangle: [[0.7, 0.3], [0.17, 0.7], [0.135, 0.04]]))
        XCTAssertFalse(GamutClamp.inside([0.1, 0.8], triangle: [[0.7, 0.3], [0.17, 0.7], [0.135, 0.04]]))
        XCTAssertFalse(GamutClamp.inside([0.2], triangle: unit))
    }

    func testClamp() {
        XCTAssertEqual(GamutClamp.clamp([0.25, 0.25], triangle: unit), [0.25, 0.25])
        let a = GamutClamp.clamp([1, 1], triangle: unit)
        XCTAssertEqual(a[0], 0.5, accuracy: 1e-12)
        XCTAssertEqual(a[1], 0.5, accuracy: 1e-12)
        XCTAssertEqual(GamutClamp.clamp([-1, 0.5], triangle: unit), [0, 0.5])
        XCTAssertEqual(GamutClamp.clamp([2, -1], triangle: unit), [1, 0])
        XCTAssertEqual(GamutClamp.clamp([0.5, 0.5], triangle: [[0, 0], [1, 0]]), [0.5, 0.5])
    }
}
