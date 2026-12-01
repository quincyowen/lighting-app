import XCTest
@testable import LightEngine

final class RecentListTests: XCTestCase {
    func testAdding() {
        XCTAssertEqual(RecentList.adding(["a", "b", "c"], "b", limit: 5), ["b", "a", "c"])
        XCTAssertEqual(RecentList.adding(["a", "b", "c"], "d", limit: 3), ["d", "a", "b"])
        XCTAssertEqual(RecentList.adding([], "a", limit: 0), ["a"])
        XCTAssertEqual(RecentList.adding(["a", "A"], "a", limit: 5), ["a", "A"])
    }

    func testRemovingMissing() {
        XCTAssertEqual(RecentList.removingMissing(["a", "b", "c"], existing: ["c", "a"]), ["a", "c"])
        XCTAssertEqual(RecentList.removingMissing(["a"], existing: []), [])
    }
}
