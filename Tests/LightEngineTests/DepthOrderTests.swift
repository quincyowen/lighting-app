import XCTest
@testable import LightEngine

final class DepthOrderTests: XCTestCase {
    func testOrder() {
        let s: [ScreenPos?] = [ScreenPos(x: 0, y: 0, depth: 2), ScreenPos(x: 0, y: 0, depth: 9), nil, ScreenPos(x: 0, y: 0, depth: 5)]
        XCTAssertEqual(DepthOrder.backToFront(s), [1, 3, 0])
    }

    func testTiesAndExcluded() {
        let s: [ScreenPos?] = [ScreenPos(x: 0, y: 0, depth: 4), ScreenPos(x: 1, y: 0, depth: 4), ScreenPos(x: 0, y: 0, depth: 0), ScreenPos(x: 0, y: 0, depth: -3), ScreenPos(x: 0, y: 0, depth: 4)]
        XCTAssertEqual(DepthOrder.backToFront(s), [0, 1, 4])
        XCTAssertEqual(DepthOrder.backToFront([]), [])
        XCTAssertEqual(DepthOrder.backToFront([nil, nil]), [])
    }
}
