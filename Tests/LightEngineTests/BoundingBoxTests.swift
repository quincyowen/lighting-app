import XCTest
@testable import LightEngine

final class BoundingBoxTests: XCTestCase {
    func testBox() {
        let b = BoundingBox.of([[0.5, 0.25], [0.1, 0.75], [9], [0.25, 0.5]])
        XCTAssertEqual(b, [0.1, 0.25, 0.5, 0.75])
        XCTAssertNil(BoundingBox.of([[1]]))
        XCTAssertEqual(BoundingBox.center([0, 0, 1, 0.5]), [0.5, 0.25])
        XCTAssertEqual(BoundingBox.center([1]), [0, 0])
        XCTAssertTrue(BoundingBox.contains([0, 0, 1, 1], x: 1, y: 0))
        XCTAssertFalse(BoundingBox.contains([0, 0, 1, 1], x: 1.01, y: 0.5))
        XCTAssertFalse(BoundingBox.contains([0, 0], x: 0, y: 0))
        XCTAssertEqual(BoundingBox.padded([0.25, 0.25, 0.5, 0.5], by: 0.25), [0, 0, 0.75, 0.75])
    }
}
