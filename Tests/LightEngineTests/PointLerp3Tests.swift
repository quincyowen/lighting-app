import XCTest
@testable import LightEngine

final class PointLerp3Tests: XCTestCase {
    func testLerp() {
        XCTAssertEqual(PointLerp3.lerp([0, 0, 0], [10, 20, 30], t: 0.5), [5, 10, 15])
        XCTAssertEqual(PointLerp3.lerp([1, 1, 1], [3, 3, 3], t: 0), [1, 1, 1])
        XCTAssertEqual(PointLerp3.lerp([1, 1, 1], [3, 3, 3], t: 1), [3, 3, 3])
        XCTAssertEqual(PointLerp3.lerp([0, 0, 0], [1, 2, 4], t: 2), [2, 4, 8])
    }

    func testWrongCount() {
        XCTAssertNil(PointLerp3.lerp([0, 0], [1, 1, 1], t: 0.5))
        XCTAssertNil(PointLerp3.lerp([0, 0, 0], [1, 1, 1, 1], t: 0.5))
    }
}
