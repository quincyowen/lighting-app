import XCTest
@testable import LightEngine

final class ClickCounterTests: XCTestCase {
    func testCounts() {
        var c = ClickCounter()
        XCTAssertEqual(c.click(at: 0, x: 10, y: 10), 1)
        XCTAssertEqual(c.click(at: 0.3, x: 12, y: 11), 2)
        XCTAssertEqual(c.click(at: 0.6, x: 12, y: 11), 3)
        XCTAssertEqual(c.click(at: 1.5, x: 12, y: 11), 1)
        XCTAssertEqual(c.click(at: 1.7, x: 30, y: 11), 1)
        XCTAssertEqual(c.click(at: 1.9, x: 32, y: 14), 2)
        c.reset()
        XCTAssertEqual(c.click(at: 2.0, x: 33, y: 15), 1)
    }

    func testCustom() {
        var c = ClickCounter(interval: 1, maxDistance: 0)
        XCTAssertEqual(c.click(at: 0, x: 0, y: 0), 1)
        XCTAssertEqual(c.click(at: 1, x: 0, y: 0), 2)
        XCTAssertEqual(c.click(at: 1.5, x: 0.1, y: 0), 1)
    }
}
