import XCTest
@testable import LightEngine

final class StageGridSnapTests: XCTestCase {
    func testSnapValue() {
        XCTAssertEqual(StageGridSnap.snap(0.26, divisions: 4), 0.25, accuracy: 1e-9)
        XCTAssertEqual(StageGridSnap.snap(0.38, divisions: 4), 0.5, accuracy: 1e-9)
        XCTAssertEqual(StageGridSnap.snap(-0.2, divisions: 4), 0, accuracy: 1e-9)
        XCTAssertEqual(StageGridSnap.snap(1.3, divisions: 10), 1, accuracy: 1e-9)
        XCTAssertEqual(StageGridSnap.snap(0.333, divisions: 0), 0.333, accuracy: 1e-9)
    }

    func testSnapPoint() {
        let p = StageGridSnap.snap(x: 0.12, y: 0.88, divisions: 8)
        XCTAssertEqual(p.x, 0.125, accuracy: 1e-9)
        XCTAssertEqual(p.y, 0.875, accuracy: 1e-9)
    }

    func testCell() {
        let a = StageGridSnap.cell(x: 0.5, y: 0.99, divisions: 4)
        XCTAssertEqual([a.column, a.row], [2, 3])
        let b = StageGridSnap.cell(x: 1.0, y: 0, divisions: 4)
        XCTAssertEqual([b.column, b.row], [3, 0])
        let c = StageGridSnap.cell(x: -1, y: 2, divisions: 4)
        XCTAssertEqual([c.column, c.row], [0, 3])
        let d = StageGridSnap.cell(x: 0.7, y: 0.7, divisions: 0)
        XCTAssertEqual([d.column, d.row], [0, 0])
    }
}
