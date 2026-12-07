import XCTest
@testable import LightEngine

final class FloorGridLinesTests: XCTestCase {
    func testGrid() {
        let g = FloorGridLines.lines(halfSize: 2, spacing: 1)
        XCTAssertEqual(g.count, 10)
        XCTAssertEqual(g[0], [-2, -2, -2, 2])
        XCTAssertEqual(g[2], [0, -2, 0, 2])
        XCTAssertEqual(g[5], [-2, -2, 2, -2])
        XCTAssertEqual(g[9], [-2, 2, 2, 2])
        let h = FloorGridLines.lines(halfSize: 2, spacing: 0.75)
        XCTAssertEqual(h.count, 10)
        XCTAssertEqual(h[0], [-1.5, -2, -1.5, 2])
        XCTAssertEqual(FloorGridLines.lines(halfSize: 0.5, spacing: 1).count, 2)
    }

    func testRejectsAndCap() {
        XCTAssertEqual(FloorGridLines.lines(halfSize: 1000, spacing: 1).count, 0)
        XCTAssertEqual(FloorGridLines.lines(halfSize: 100, spacing: 1).count, 402)
        XCTAssertEqual(FloorGridLines.lines(halfSize: 2, spacing: 0).count, 0)
        XCTAssertEqual(FloorGridLines.lines(halfSize: .infinity, spacing: 1).count, 0)
        XCTAssertEqual(FloorGridLines.lines(halfSize: 2, spacing: .nan).count, 0)
    }
}
