import XCTest
@testable import LightEngine

final class TokenFilterTests: XCTestCase {
    func testMatches() {
        XCTAssertTrue(TokenFilter.matches("Front Wash Caf\u{00E9}", query: "cafe wash"))
        XCTAssertFalse(TokenFilter.matches("Front Wash", query: "spot"))
        XCTAssertTrue(TokenFilter.matches("X", query: "   "))
        XCTAssertEqual(TokenFilter.fold("  \u{00C9}T\u{00C9} "), "ete")
    }

    func testFilter() {
        XCTAssertEqual(TokenFilter.filter(["Blue Wash", "Wash Amber", "Spot Blue", "Washer"], query: "wash"), ["Wash Amber", "Washer", "Blue Wash"])
        XCTAssertEqual(TokenFilter.filter(["\u{00C1} Spot", "Back"], query: "a"), ["\u{00C1} Spot", "Back"])
        XCTAssertEqual(TokenFilter.filter(["A", "B"], query: ""), ["A", "B"])
        XCTAssertEqual(TokenFilter.filter(["Spot 1", "Wash 1"], query: "1 wash"), ["Wash 1"])
    }
}
