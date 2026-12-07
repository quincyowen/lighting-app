import XCTest
@testable import LightEngine

final class TwoFingerDeltaTests: XCTestCase {
    func check(_ c: TwoFingerChange?, _ s: Double, _ r: Double, _ px: Double, _ py: Double, file: StaticString = #filePath, line: UInt = #line) {
        guard let c = c else { return XCTFail("nil", file: file, line: line) }
        XCTAssertEqual(c.scale, s, accuracy: 1e-9, file: file, line: line)
        XCTAssertEqual(c.rotationDegrees, r, accuracy: 1e-9, file: file, line: line)
        XCTAssertEqual(c.panX, px, accuracy: 1e-9, file: file, line: line)
        XCTAssertEqual(c.panY, py, accuracy: 1e-9, file: file, line: line)
    }

    func testPinchTwistPan() {
        check(TwoFingerDelta.change(a0: [0, 0], b0: [10, 0], a1: [0, 0], b1: [0, 20]), 2, 90, -5, 10)
        check(TwoFingerDelta.change(a0: [0, 0], b0: [10, 0], a1: [5, 5], b1: [15, 5]), 1, 0, 5, 5)
        check(TwoFingerDelta.change(a0: [0, 0], b0: [10, 0], a1: [10, 0], b1: [0, 0]), 1, 180, 0, 0)
    }

    func testWrapAndRejects() {
        check(TwoFingerDelta.change(a0: [0, 0], b0: [-10, 1], a1: [0, 0], b1: [-10, -1]), 1, 2 * atan2(1.0, 10.0) * 180 / Double.pi, 0, -1)
        XCTAssertNil(TwoFingerDelta.change(a0: [0, 0], b0: [0, 0], a1: [0, 0], b1: [1, 1]))
        XCTAssertNil(TwoFingerDelta.change(a0: [0], b0: [1, 0], a1: [0, 0], b1: [1, 1]))
    }
}
