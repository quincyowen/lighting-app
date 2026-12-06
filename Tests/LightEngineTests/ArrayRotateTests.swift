import XCTest
@testable import LightEngine

final class ArrayRotateTests: XCTestCase {
func testRotate() {
        XCTAssertEqual(ArrayRotate.rotated([1, 2, 3, 4], by: 1), [2, 3, 4, 1])
        XCTAssertEqual(ArrayRotate.rotated([1, 2, 3, 4], by: -1), [4, 1, 2, 3])
        XCTAssertEqual(ArrayRotate.rotated([1, 2, 3, 4], by: 9), [2, 3, 4, 1])
        XCTAssertEqual(ArrayRotate.rotated([Int](), by: 3), [])
        XCTAssertEqual(ArrayRotate.rotated(["a", "b"], by: 0), ["a", "b"])
    }

    func testPingPong() {
        XCTAssertEqual(ArrayRotate.pingPong([1, 2, 3]), [1, 2, 3, 2])
        XCTAssertEqual(ArrayRotate.pingPong([1, 2, 3, 4]), [1, 2, 3, 4, 3, 2])
        XCTAssertEqual(ArrayRotate.pingPong([1, 2]), [1, 2])
        XCTAssertEqual(ArrayRotate.pingPong([7]), [7])
        XCTAssertEqual(ArrayRotate.pingPong([Int]()), [])
    }
}
