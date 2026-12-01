import XCTest
@testable import LightEngine

final class FeetInchesEntryTests: XCTestCase {
    func testInches() {
        XCTAssertEqual(FeetInchesEntry.inches("12' 6\""), 150)
        XCTAssertEqual(FeetInchesEntry.inches("12'"), 144)
        XCTAssertEqual(FeetInchesEntry.inches("6\""), 6)
        XCTAssertEqual(FeetInchesEntry.inches(" 3'11\" "), 47)
        XCTAssertEqual(FeetInchesEntry.inches("18\""), 18)
        XCTAssertNil(FeetInchesEntry.inches("12"))
        XCTAssertNil(FeetInchesEntry.inches("6\"2'"))
        XCTAssertNil(FeetInchesEntry.inches("1'2'"))
        XCTAssertNil(FeetInchesEntry.inches("''"))
        XCTAssertNil(FeetInchesEntry.inches("a'"))
        XCTAssertNil(FeetInchesEntry.inches("  "))
    }
}
