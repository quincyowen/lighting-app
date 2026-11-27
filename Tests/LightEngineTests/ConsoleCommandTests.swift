import XCTest
@testable import LightEngine

final class ConsoleCommandTests: XCTestCase {
    func testValid() {
        XCTAssertEqual(ConsoleCommand.parse("1 thru 4 at 50"), ConsoleSelection(ids: [1, 2, 3, 4], level: 0.5))
        XCTAssertEqual(ConsoleCommand.parse("1 thru 5 - 3"), ConsoleSelection(ids: [1, 2, 4, 5], level: nil))
        XCTAssertEqual(ConsoleCommand.parse("5 thru 3 + 9 at full"), ConsoleSelection(ids: [5, 4, 3, 9], level: 1))
        XCTAssertEqual(ConsoleCommand.parse("2 + 2 at 150"), ConsoleSelection(ids: [2], level: 1))
        XCTAssertEqual(ConsoleCommand.parse("  1  AT 0 "), ConsoleSelection(ids: [1], level: 0))
        XCTAssertEqual(ConsoleCommand.parse("7"), ConsoleSelection(ids: [7], level: nil))
    }

    func testInvalid() {
        XCTAssertNil(ConsoleCommand.parse(""))
        XCTAssertNil(ConsoleCommand.parse("at 50"))
        XCTAssertNil(ConsoleCommand.parse("1 thru"))
        XCTAssertNil(ConsoleCommand.parse("1 at"))
        XCTAssertNil(ConsoleCommand.parse("1 at 50 + 2"))
        XCTAssertNil(ConsoleCommand.parse("1 plus 2"))
    }
}
