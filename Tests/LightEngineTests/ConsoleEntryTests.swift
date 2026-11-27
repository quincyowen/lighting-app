import XCTest
@testable import LightEngine

final class ConsoleEntryTests: XCTestCase {
    func testTimeEntryStyle() throws {
        let style = TimeEntryStyle()
        XCTAssertEqual(style.format(0.25), "0.25s")
        XCTAssertEqual(style.format(2), "2s")
        XCTAssertEqual(style.format(90), "1:30")
        XCTAssertEqual(style.format(90.5), "90.5s")
        XCTAssertEqual(try style.parseStrategy.parse("1:30"), 90)
        XCTAssertEqual(try style.parseStrategy.parse(style.format(0.25)), 0.25)
        XCTAssertThrowsError(try style.parseStrategy.parse("soon"))
    }

    func testFixtureIDsPreferMatchingIDThenPosition() {
        let selection = ConsoleSelection(ids: [2, 9, 1, 3], level: nil)
        XCTAssertEqual(ConsoleCommand.fixtureIDs(selection, fixtures: ["a", "b", "2"]), ["2", "a"])
        XCTAssertEqual(ConsoleCommand.fixtureIDs(ConsoleSelection(ids: [1, 3], level: nil), fixtures: ["a", "b", "c"]), ["a", "c"])
    }
}
