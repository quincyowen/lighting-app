import XCTest
@testable import LightEngine

final class Vec3CrossTests: XCTestCase {
    func testCross() {
        XCTAssertEqual(Vec3Cross.cross([1, 0, 0], [0, 1, 0]), [0, 0, 1])
        XCTAssertEqual(Vec3Cross.cross([0, 1, 0], [1, 0, 0]), [0, 0, -1])
        XCTAssertEqual(Vec3Cross.cross([1, 2, 3], [4, 5, 6]), [-3, 6, -3])
        XCTAssertEqual(Vec3Cross.cross([2, 2, 2], [1, 1, 1]), [0, 0, 0])
    }

    func testWrongCount() {
        XCTAssertNil(Vec3Cross.cross([1, 0], [0, 1, 0]))
        XCTAssertNil(Vec3Cross.cross([1, 0, 0], []))
    }
}
