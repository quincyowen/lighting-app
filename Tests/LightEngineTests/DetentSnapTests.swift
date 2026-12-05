import XCTest
@testable import LightEngine

final class DetentSnapTests: XCTestCase {
func testSnapsWithinTolerance() {
        XCTAssertEqual(DetentSnap.snap(0.48, detents: [0, 0.5, 1], tolerance: 0.05), 0.5)
        XCTAssertEqual(DetentSnap.snap(0.97, detents: [0, 0.5, 1], tolerance: 0.05), 1)
        XCTAssertEqual(DetentSnap.snap(0.02, detents: [0, 0.5, 1], tolerance: 0.05), 0)
    }

    func testOutsideToleranceAndTies() {
        XCTAssertEqual(DetentSnap.snap(0.3, detents: [0, 0.5, 1], tolerance: 0.05), 0.3)
        XCTAssertEqual(DetentSnap.snap(0.25, detents: [0.5, 0], tolerance: 0.3), 0)
        XCTAssertEqual(DetentSnap.snap(0.4, detents: [], tolerance: 1), 0.4)
    }
}
