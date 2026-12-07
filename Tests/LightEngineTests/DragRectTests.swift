import XCTest
@testable import LightEngine

final class DragRectTests: XCTestCase {
    func testDirections() {
        XCTAssertEqual(DragRect.rect(x0: 10, y0: 20, x1: 30, y1: 50), [10, 20, 20, 30])
        XCTAssertEqual(DragRect.rect(x0: 30, y0: 50, x1: 10, y1: 20), [10, 20, 20, 30])
        XCTAssertEqual(DragRect.rect(x0: 30, y0: 20, x1: 10, y1: 50), [10, 20, 20, 30])
    }

    func testZeroSize() {
        XCTAssertEqual(DragRect.rect(x0: 5, y0: 5, x1: 5, y1: 5), [5, 5, 0, 0])
        XCTAssertEqual(DragRect.rect(x0: -5, y0: 0, x1: 5, y1: 0), [-5, 0, 10, 0])
    }
}
