import XCTest
@testable import LightEngine

final class DragGateTests: XCTestCase {
    func testDrag() {
        var g = DragGate()
        XCTAssertFalse(g.move(x: 50, y: 50))
        g.begin(x: 10, y: 10)
        XCTAssertFalse(g.move(x: 12, y: 12))
        XCTAssertFalse(g.move(x: 13, y: 10))
        XCTAssertTrue(g.move(x: 13, y: 12))
        XCTAssertTrue(g.move(x: 10, y: 10))
        XCTAssertTrue(g.isDragging)
        XCTAssertTrue(g.end())
        XCTAssertFalse(g.isDragging)
    }

    func testClick() {
        var g = DragGate(threshold: 10)
        g.begin(x: 0, y: 0)
        XCTAssertFalse(g.move(x: 6, y: 8))
        XCTAssertFalse(g.end())
        XCTAssertFalse(g.move(x: 100, y: 100))
    }
}
