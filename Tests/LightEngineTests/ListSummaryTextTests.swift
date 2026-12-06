import XCTest
@testable import LightEngine

final class ListSummaryTextTests: XCTestCase {
    func testSummaries() {
        XCTAssertEqual(ListSummaryText.text(["Dimmer", "Red", "Green", "Blue", "White", "Strobe"], maxShown: 3, empty: "None"), "Dimmer, Red, Green +3 more")
        XCTAssertEqual(ListSummaryText.text(["A", " B "], maxShown: 3, empty: "-"), "A, B")
        XCTAssertEqual(ListSummaryText.text(["A", "B"], maxShown: 0, empty: ""), "A +1 more")
    }

    func testEmpty() {
        XCTAssertEqual(ListSummaryText.text([], maxShown: 2, empty: "None"), "None")
        XCTAssertEqual(ListSummaryText.text(["", "  "], maxShown: 2, empty: "None"), "None")
    }
}
