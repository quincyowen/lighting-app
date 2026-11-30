import XCTest
@testable import LightEngine

final class MarkerNavTests: XCTestCase {
    private let markers: [Double] = [30, 0, 12.5, 61]

    func testNextAndPrevious() {
        XCTAssertEqual(MarkerNav.next(markers, after: 12.5), 30)
        XCTAssertEqual(MarkerNav.next(markers, after: 5), 12.5)
        XCTAssertNil(MarkerNav.next(markers, after: 61))
        XCTAssertEqual(MarkerNav.previous(markers, before: 31, grace: 2), 12.5)
        XCTAssertEqual(MarkerNav.previous(markers, before: 33, grace: 2), 30)
        XCTAssertEqual(MarkerNav.previous(markers, before: 33, grace: -5), 30)
        XCTAssertNil(MarkerNav.previous(markers, before: 0.5, grace: 1))
    }

    func testSnap() {
        XCTAssertEqual(MarkerNav.snap(29.6, markers: markers, tolerance: 0.5), 30)
        XCTAssertEqual(MarkerNav.snap(28, markers: markers, tolerance: 0.5), 28)
        XCTAssertEqual(MarkerNav.snap(5, markers: [4, 6], tolerance: 1), 4)
        XCTAssertEqual(MarkerNav.snap(5, markers: [], tolerance: 1), 5)
    }
}
