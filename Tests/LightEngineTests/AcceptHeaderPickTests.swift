import XCTest
@testable import LightEngine

final class AcceptHeaderPickTests: XCTestCase {
    func testEntries() {
        XCTAssertEqual(AcceptHeaderPick.entries("text/html;q=0.8, application/json"), [AcceptEntry(type: "text/html", q: 0.8), AcceptEntry(type: "application/json", q: 1)])
        XCTAssertEqual(AcceptHeaderPick.entries("A/B; Q=2, , x/y;q=bad"), [AcceptEntry(type: "a/b", q: 1), AcceptEntry(type: "x/y", q: 1)])
    }

    func testBest() {
        XCTAssertEqual(AcceptHeaderPick.best("text/html;q=0.8, application/json", offered: ["text/html", "application/json"]), "application/json")
        XCTAssertEqual(AcceptHeaderPick.best("*/*", offered: ["text/csv", "application/json"]), "text/csv")
        XCTAssertEqual(AcceptHeaderPick.best("application/*;q=0.5, text/csv;q=0.4", offered: ["text/csv", "application/json"]), "application/json")
        XCTAssertNil(AcceptHeaderPick.best("application/json;q=0, */*", offered: ["application/json"]))
        XCTAssertEqual(AcceptHeaderPick.best(nil, offered: ["a/b"]), "a/b")
        XCTAssertEqual(AcceptHeaderPick.best("  ", offered: ["a/b"]), "a/b")
        XCTAssertNil(AcceptHeaderPick.best("image/png", offered: ["text/plain"]))
    }
}
