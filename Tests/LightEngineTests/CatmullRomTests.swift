import XCTest
@testable import LightEngine

final class CatmullRomTests: XCTestCase {
    func testThroughPoints() {
        let pts: [[Double]] = [[0, 0], [10, 20], [20, 0], [30, 20]]
        XCTAssertEqual(CatmullRom.point(pts, t: 0), [0, 0])
        XCTAssertEqual(CatmullRom.point(pts, t: 1.0 / 3.0)!, [10, 20])
        XCTAssertEqual(CatmullRom.point(pts, t: 1), [30, 20])
        XCTAssertEqual(CatmullRom.point(pts, t: 2), [30, 20])
        let mid = CatmullRom.point(pts, t: 0.5)!
        XCTAssertEqual(mid[0], 15, accuracy: 1e-9)
        XCTAssertEqual(mid[1], 10, accuracy: 1e-9)
        let first = CatmullRom.point(pts, t: 1.0 / 6.0)!
        XCTAssertEqual(first[0], 4.375, accuracy: 1e-9)
        XCTAssertEqual(first[1], 11.25, accuracy: 1e-9)
    }

    func testLineAndInvalid() {
        XCTAssertEqual(CatmullRom.point([[0], [10]], t: 0.25)![0], 2.03125, accuracy: 1e-9)
        XCTAssertNil(CatmullRom.point([[1, 2]], t: 0.5))
        XCTAssertNil(CatmullRom.point([[1, 2], [3]], t: 0.5))
        XCTAssertNil(CatmullRom.point([[], []], t: 0.5))
    }
}
