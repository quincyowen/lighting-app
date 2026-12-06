import XCTest
@testable import LightEngine

final class ScreenPickTests: XCTestCase {
    func testNearestWithinRadius() {
        let pts: [ScreenPos?] = [ScreenPos(x: 0, y: 0, depth: 5), ScreenPos(x: 10, y: 0, depth: 5), nil, ScreenPos(x: 3, y: 4, depth: 1)]
        XCTAssertEqual(ScreenPick.nearest(screen: pts, x: 9, y: 0, maxDistance: 6), 1)
        XCTAssertEqual(ScreenPick.nearest(screen: pts, x: 1, y: 1, maxDistance: 6), 0)
        XCTAssertNil(ScreenPick.nearest(screen: pts, x: 50, y: 50, maxDistance: 6))
        XCTAssertNil(ScreenPick.nearest(screen: [], x: 0, y: 0, maxDistance: 6))
    }

    func testTiesAndBehindCamera() {
        let pts: [ScreenPos?] = [ScreenPos(x: 5, y: 0, depth: 8), ScreenPos(x: -5, y: 0, depth: 3), ScreenPos(x: 0, y: 5, depth: 3), ScreenPos(x: 0, y: 0, depth: -2)]
        XCTAssertEqual(ScreenPick.nearest(screen: pts, x: 0, y: 0, maxDistance: 10), 1)
        XCTAssertNil(ScreenPick.nearest(screen: [ScreenPos(x: 0, y: 0, depth: 0)], x: 0, y: 0, maxDistance: 10))
    }
}
