import XCTest
@testable import LightEngine

final class RGBWSplitTests: XCTestCase {
    func testSplit() {
        XCTAssertEqual(RGBWSplit.split(red: 1, green: 0.5, blue: 0.25), [0.75, 0.25, 0, 0.25])
        XCTAssertEqual(RGBWSplit.split(red: 0, green: 1, blue: 1), [0, 1, 1, 0])
        XCTAssertEqual(RGBWSplit.split(red: 1, green: 1, blue: 1), [0, 0, 0, 1])
    }

    func testMerge() {
        XCTAssertEqual(RGBWSplit.merge(red: 0.75, green: 0.25, blue: 0, white: 0.25), [1, 0.5, 0.25])
        XCTAssertEqual(RGBWSplit.merge(red: 1, green: 1, blue: 0, white: 0.5), [1, 1, 0.5])
    }
}
