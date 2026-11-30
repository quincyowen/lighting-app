import XCTest
@testable import LightEngine

final class CommandHistoryTests: XCTestCase {
    func testBrowseAndDraft() {
        var h = CommandHistory(limit: 10)
        h.add("Fixture 1 At 50")
        h.add("Go Seq 2")
        XCTAssertEqual(h.previous(draft: "Group 3"), "Go Seq 2")
        XCTAssertEqual(h.previous(draft: "ignored"), "Fixture 1 At 50")
        XCTAssertEqual(h.previous(draft: "ignored"), "Fixture 1 At 50")
        XCTAssertEqual(h.next(), "Go Seq 2")
        XCTAssertEqual(h.next(), "Group 3")
        XCTAssertNil(h.next())
    }

    func testAddRules() {
        var h = CommandHistory(limit: 2)
        h.add("  A  ")
        h.add("A")
        h.add("   ")
        XCTAssertEqual(h.entries, ["A"])
        h.add("B")
        h.add("C")
        XCTAssertEqual(h.entries, ["B", "C"])
        XCTAssertEqual(h.previous(draft: "x"), "C")
        h.add("D")
        XCTAssertNil(h.next())
        XCTAssertEqual(h.previous(draft: ""), "D")
    }

    func testEmpty() {
        var h = CommandHistory(limit: 0)
        XCTAssertNil(h.previous(draft: "x"))
        XCTAssertNil(h.next())
        h.add("A")
        h.add("B")
        XCTAssertEqual(h.entries, ["B"])
    }
}
