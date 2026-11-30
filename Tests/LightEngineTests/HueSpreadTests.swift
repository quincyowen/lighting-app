import XCTest
@testable import LightEngine

final class HueSpreadTests: XCTestCase {
    private func same(_ a: [Double], _ b: [Double], file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(a.count, b.count, file: file, line: line)
        for (x, y) in zip(a, b) { XCTAssertEqual(x, y, accuracy: 1e-9, file: file, line: line) }
    }

    func testShortWayWrapsThroughRed() {
        same(HueSpread.hues(count: 3, start: 350, end: 10, longWay: false), [350, 0, 10])
        same(HueSpread.hues(count: 2, start: 10, end: 190, longWay: false), [10, 190])
    }

    func testLongWayGoesTheOtherDirection() {
        same(HueSpread.hues(count: 3, start: 350, end: 10, longWay: true), [350, 180, 10])
        same(HueSpread.hues(count: 5, start: 0, end: 0, longWay: true), [0, 90, 180, 270, 0])
    }

    func testEdgeCounts() {
        XCTAssertEqual(HueSpread.hues(count: 0, start: 0, end: 90, longWay: false), [])
        same(HueSpread.hues(count: 1, start: 370, end: 0, longWay: false), [10])
        same(HueSpread.hues(count: 3, start: 0, end: 0, longWay: false), [0, 0, 0])
    }
}
