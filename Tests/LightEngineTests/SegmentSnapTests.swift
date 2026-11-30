import XCTest
@testable import LightEngine

final class SegmentSnapTests: XCTestCase {
    private let truss: [[Double]] = [[0, 0, 10, 0], [0, 5, 10, 5], [1, 2]]

    func testProject() {
        XCTAssertEqual(SegmentSnap.project([3, 2], onto: truss[0]), [3, 0])
        XCTAssertEqual(SegmentSnap.project([-4, 1], onto: truss[0]), [0, 0])
        XCTAssertEqual(SegmentSnap.project([12, 3], onto: truss[0]), [10, 0])
        XCTAssertEqual(SegmentSnap.project([4, 4], onto: [1, 1, 1, 1]), [1, 1])
        XCTAssertEqual(SegmentSnap.project([4, 4], onto: [1, 1]), [4, 4])
    }

    func testNearest() {
        XCTAssertEqual(SegmentSnap.nearest([3, 2], segments: truss, radius: 3), 0)
        XCTAssertEqual(SegmentSnap.nearest([3, 4], segments: truss, radius: 3), 1)
        XCTAssertEqual(SegmentSnap.nearest([3, 2.5], segments: truss, radius: 3), 0)
        XCTAssertNil(SegmentSnap.nearest([3, 20], segments: truss, radius: 3))
        XCTAssertNil(SegmentSnap.nearest([3], segments: truss, radius: 3))
    }

    func testSnap() {
        XCTAssertEqual(SegmentSnap.snap([3, 4], segments: truss, radius: 3), [3, 5])
        XCTAssertEqual(SegmentSnap.snap([13, 4], segments: truss, radius: 3.2), [10, 5])
        XCTAssertNil(SegmentSnap.snap([13, 4], segments: truss, radius: 3))
    }
}
