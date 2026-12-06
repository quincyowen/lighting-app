import XCTest
@testable import LightEngine

final class PatchRangeTextTests: XCTestCase {
    func testAddress() {
        XCTAssertEqual(PatchRangeText.address(universe: 2, channel: 5), "2.005")
        XCTAssertEqual(PatchRangeText.address(universe: 10, channel: 512), "10.512")
    }

    func testRanges() {
        XCTAssertEqual(PatchRangeText.text(universe: 1, start: 1, count: 12), "1.001\u{2013}1.012")
        XCTAssertEqual(PatchRangeText.text(universe: 3, start: 100, count: 1), "3.100")
        XCTAssertEqual(PatchRangeText.text(universe: 1, start: 510, count: 6), "1.510\u{2013}2.003")
        XCTAssertEqual(PatchRangeText.text(universe: 2, start: 7, count: 0), "2.007")
    }
}
