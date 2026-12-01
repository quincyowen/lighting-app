import XCTest
@testable import LightEngine

final class PanPathTests: XCTestCase {
    func testEquivalents() {
        XCTAssertEqual(PanPath.equivalents(10, range: 540), [10, 370])
        XCTAssertEqual(PanPath.equivalents(200, range: 540), [200])
        XCTAssertEqual(PanPath.equivalents(-10, range: 540), [350])
        XCTAssertEqual(PanPath.equivalents(730, range: 540), [10, 370])
        XCTAssertEqual(PanPath.equivalents(0, range: 360), [0, 360])
        XCTAssertEqual(PanPath.equivalents(90, range: 0), [])
    }

    func testNearest() {
        XCTAssertEqual(PanPath.nearest(target: 10, current: 300, range: 540), 370)
        XCTAssertEqual(PanPath.nearest(target: 10, current: 100, range: 540), 10)
        XCTAssertEqual(PanPath.nearest(target: 0, current: 350, range: 360), 360)
        XCTAssertEqual(PanPath.nearest(target: 90, current: 270, range: 540), 90)
        XCTAssertEqual(PanPath.nearest(target: 180, current: 0, range: 360), 180)
        XCTAssertNil(PanPath.nearest(target: 180, current: 0, range: 90))
    }
}
