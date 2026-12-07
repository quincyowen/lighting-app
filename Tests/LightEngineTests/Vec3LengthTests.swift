import XCTest
@testable import LightEngine

final class Vec3LengthTests: XCTestCase {
    func testLength() {
        XCTAssertEqual(Vec3Length.length([3, 4, 0]) ?? -1, 5, accuracy: 1e-12)
        XCTAssertEqual(Vec3Length.length([1, 2, 2]) ?? -1, 3, accuracy: 1e-12)
        XCTAssertEqual(Vec3Length.length([0, 0, 0]) ?? -1, 0, accuracy: 1e-12)
    }

    func testWrongCount() {
        XCTAssertNil(Vec3Length.length([1, 2]))
        XCTAssertNil(Vec3Length.length([]))
        XCTAssertNil(Vec3Length.length([1, 2, 3, 4]))
    }
}
