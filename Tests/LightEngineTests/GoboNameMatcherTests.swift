import XCTest
@testable import LightEngine

final class GoboNameMatcherTests: XCTestCase {
    func testKey() {
        XCTAssertEqual(GoboNameMatcher.key("Gobo 3 - Dots (Rotating)"), "dots rotating")
        XCTAssertEqual(GoboNameMatcher.key("Star_Breakup"), "star breakup")
        XCTAssertEqual(GoboNameMatcher.key("Gobo 4"), "")
        XCTAssertEqual(GoboNameMatcher.key("  OPEN "), "open")
    }

    func testMatch() {
        XCTAssertEqual(GoboNameMatcher.match("Gobo 3 (Dots)", slots: ["Open", "Dots", "Star"]), 1)
        XCTAssertEqual(GoboNameMatcher.match("Star Breakup", slots: ["Open", "Breakup"]), 1)
        XCTAssertEqual(GoboNameMatcher.match("Flames", slots: ["Open", "Flame"]), 1)
        XCTAssertEqual(GoboNameMatcher.match("Dots", slots: ["Dots Ring", "Dots"]), 1)
        XCTAssertEqual(GoboNameMatcher.match("open", slots: ["Gobo 1", "Open"]), 1)
    }

    func testNoMatch() {
        XCTAssertNil(GoboNameMatcher.match("Gobo 4", slots: ["Dots"]))
        XCTAssertNil(GoboNameMatcher.match("Triangle", slots: ["Dots", "Star"]))
        XCTAssertNil(GoboNameMatcher.match("Dots", slots: []))
        XCTAssertNil(GoboNameMatcher.match("Dots", slots: ["Gobo 2"]))
    }
}
