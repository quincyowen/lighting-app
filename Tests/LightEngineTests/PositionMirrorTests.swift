import XCTest
@testable import LightEngine

final class PositionMirrorTests: XCTestCase {
    func testMirror() {
        XCTAssertEqual(PositionMirror.mirror(0.25), 0.75)
        XCTAssertEqual(PositionMirror.mirror(1), 0)
    }

    func testMirrorRight() {
        XCTAssertEqual(PositionMirror.mirrorRight(xs: [0, 1, 3, 4], pans: [0.25, 0.25, 0.25, 0.25]), [0.25, 0.25, 0.75, 0.75])
        XCTAssertEqual(PositionMirror.mirrorRight(xs: [0, 2, 4], pans: [0.25, 0.25, 0.25]), [0.25, 0.25, 0.75])
        XCTAssertEqual(PositionMirror.mirrorRight(xs: [5, 5], pans: [0.25, 0.5]), [0.25, 0.5])
        XCTAssertEqual(PositionMirror.mirrorRight(xs: [1, 2, 3], pans: [0.25]), [0.25])
        XCTAssertEqual(PositionMirror.mirrorRight(xs: [], pans: []), [])
    }
}
