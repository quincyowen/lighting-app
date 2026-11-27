import XCTest
@testable import LightEngine

final class SwipeChaseTests: XCTestCase {
    func testLine() {
        XCTAssertEqual(SwipeChase.levels(count: 7, origin: 3, speed: 2, width: 1, t: 0), [0, 0, 0, 1, 0, 0, 0])
        XCTAssertEqual(SwipeChase.levels(count: 7, origin: 3, speed: 2, width: 1, t: 0.5), [0, 0, 1, 0, 1, 0, 0])
        XCTAssertEqual(SwipeChase.levels(count: 7, origin: 3, speed: 2, width: 1, t: 0.75), [0, 0.5, 0.5, 0, 0.5, 0.5, 0])
        XCTAssertEqual(SwipeChase.levels(count: 5, origin: 0, speed: 1, width: 1, t: 2), [0, 0, 1, 0, 0])
        XCTAssertEqual(SwipeChase.levels(count: 3, origin: 1, speed: 1, width: 0, t: 1), [1, 0, 1])
    }

    func testFinished() {
        XCTAssertFalse(SwipeChase.isFinished(count: 7, origin: 3, speed: 2, width: 1, t: 2))
        XCTAssertTrue(SwipeChase.isFinished(count: 7, origin: 3, speed: 2, width: 1, t: 2.5))
        XCTAssertFalse(SwipeChase.isFinished(count: 5, origin: 0, speed: 1, width: 1, t: 5))
        XCTAssertTrue(SwipeChase.isFinished(count: 5, origin: 0, speed: 1, width: 1, t: 5.5))
    }

    func testGrid() {
        let v = SwipeChase.levels2D(cols: 3, rows: 3, originCol: 1, originRow: 1, speed: 1, width: 1, t: 1)
        let expected = [0.5858, 1, 0.5858, 1, 0, 1, 0.5858, 1, 0.5858]
        XCTAssertEqual(v.count, 9)
        for i in 0..<9 { XCTAssertEqual(v[i], expected[i], accuracy: 0.0001) }
    }
}