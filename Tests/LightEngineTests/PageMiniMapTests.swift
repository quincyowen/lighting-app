import XCTest
@testable import LightEngine

final class PageMiniMapTests: XCTestCase {
    private let rects: [[Double]] = [[0, 0, 100, 100], [100, 0, 100, 100], [5, 5]]

    func testFitKeepsAspectAndCentres() {
        XCTAssertEqual(PageMiniMap.fit(rects, width: 120, height: 80, padding: 10), [[10, 15, 50, 50], [60, 15, 50, 50], []])
        XCTAssertEqual(PageMiniMap.fit([[10, 10, 0, 0]], width: 50, height: 50, padding: 0), [[25, 25, 0, 0]])
        XCTAssertEqual(PageMiniMap.fit([], width: 50, height: 50, padding: 0), [])
        XCTAssertEqual(PageMiniMap.fit([[1, 2, -3, 4]], width: 50, height: 50, padding: 0), [[]])
    }

    func testHitPrefersTopmost() {
        XCTAssertEqual(PageMiniMap.hit(rects, width: 120, height: 80, padding: 10, x: 30, y: 40), 0)
        XCTAssertEqual(PageMiniMap.hit(rects, width: 120, height: 80, padding: 10, x: 60, y: 40), 1)
        XCTAssertNil(PageMiniMap.hit(rects, width: 120, height: 80, padding: 10, x: 5, y: 5))
    }
}
