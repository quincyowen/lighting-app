import XCTest
@testable import LightEngine

final class MedianFilterTests: XCTestCase {
    func testMedian() {
        var f = MedianFilter(window: 3)
        XCTAssertEqual([0.5, 0.9, 0.5, 0.5, 0.0, 0.6, 0.7].map { f.feed($0) }, [0.5, 0.7, 0.5, 0.5, 0.5, 0.5, 0.6])
        var one = MedianFilter(window: 0)
        XCTAssertEqual(one.window, 1)
        XCTAssertEqual(one.feed(3), 3)
        XCTAssertEqual(one.feed(9), 9)
    }
}
