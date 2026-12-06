import XCTest
@testable import LightEngine

final class TextProgressBarTests: XCTestCase {
func testBars() {
        XCTAssertEqual(TextProgressBar.bar(0.6, width: 10), "██████░░░░")
        XCTAssertEqual(TextProgressBar.bar(0, width: 4), "░░░░")
        XCTAssertEqual(TextProgressBar.bar(1, width: 4), "████")
        XCTAssertEqual(TextProgressBar.bar(0.5, width: 3), "██░")
    }

    func testEdges() {
        XCTAssertEqual(TextProgressBar.bar(3, width: 3), "███")
        XCTAssertEqual(TextProgressBar.bar(-1, width: 3), "░░░")
        XCTAssertEqual(TextProgressBar.bar(0.5, width: 0), "")
        XCTAssertEqual(TextProgressBar.bar(Double.nan, width: 2), "░░")
    }
}
