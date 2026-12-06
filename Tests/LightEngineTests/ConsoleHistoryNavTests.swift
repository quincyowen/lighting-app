import XCTest
@testable import LightEngine

final class ConsoleHistoryNavTests: XCTestCase {
    func testSubmit() {
        var h = ConsoleHistoryNav(limit: 3)
        for s in ["go 1", "go 2", "go 2", "  ", "go 3", "go 4"] { h.submit(s) }
        XCTAssertEqual(h.entries, ["go 2", "go 3", "go 4"])
        XCTAssertNil(h.position)
        XCTAssertEqual(ConsoleHistoryNav(limit: 0).limit, 1)
    }

    func testNavigate() {
        var h = ConsoleHistoryNav(limit: 3)
        for s in ["go 2", "go 3", "go 4"] { h.submit(s) }
        XCTAssertEqual(h.up(current: "fix"), "go 4")
        XCTAssertEqual(h.up(current: "x"), "go 3")
        XCTAssertEqual(h.up(current: "x"), "go 2")
        XCTAssertEqual(h.up(current: "x"), "go 2")
        XCTAssertEqual(h.down(), "go 3")
        XCTAssertEqual(h.down(), "go 4")
        XCTAssertEqual(h.down(), "fix")
        XCTAssertEqual(h.down(), "fix")
        var e = ConsoleHistoryNav(limit: 5)
        XCTAssertEqual(e.up(current: "typed"), "typed")
    }
}
