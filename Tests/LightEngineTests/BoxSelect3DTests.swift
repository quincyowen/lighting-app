import XCTest
@testable import LightEngine

final class BoxSelect3DTests: XCTestCase {
    let pts: [ScreenPos?] = [
        ScreenPos(x: 10, y: 10, depth: 5),
        ScreenPos(x: 50, y: 50, depth: 5),
        nil,
        ScreenPos(x: 30, y: 20, depth: -1),
        ScreenPos(x: 100, y: 100, depth: 2),
    ]

    func testAnyDragDirectionAndEdges() {
        XCTAssertEqual(BoxSelect3D.select(screen: pts, x0: 0, y0: 0, x1: 60, y1: 60), [0, 1])
        XCTAssertEqual(BoxSelect3D.select(screen: pts, x0: 60, y0: 60, x1: 0, y1: 0), [0, 1])
        XCTAssertEqual(BoxSelect3D.select(screen: pts, x0: 100, y0: 0, x1: 10, y1: 100), [0, 1, 4])
    }

    func testClickAndBehindCamera() {
        XCTAssertEqual(BoxSelect3D.select(screen: pts, x0: 10, y0: 10, x1: 11, y1: 40), [])
        XCTAssertEqual(BoxSelect3D.select(screen: pts, x0: 25, y0: 15, x1: 35, y1: 25), [])
        XCTAssertEqual(BoxSelect3D.select(screen: [], x0: 0, y0: 0, x1: 50, y1: 50), [])
    }
}
