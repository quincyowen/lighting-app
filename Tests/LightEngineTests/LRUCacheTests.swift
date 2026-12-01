import XCTest
@testable import LightEngine

final class LRUCacheTests: XCTestCase {
    func testEviction() {
        var c = LRUCache<Int>(capacity: 2)
        XCTAssertNil(c.set("a", 1))
        XCTAssertNil(c.set("b", 2))
        XCTAssertEqual(c.keys, ["b", "a"])
        XCTAssertEqual(c.get("a"), 1)
        XCTAssertEqual(c.keys, ["a", "b"])
        XCTAssertEqual(c.set("c", 3), "b")
        XCTAssertEqual(c.keys, ["c", "a"])
        XCTAssertNil(c.get("b"))
        XCTAssertNil(c.set("a", 10))
        XCTAssertEqual(c.keys, ["a", "c"])
        XCTAssertEqual(c.get("a"), 10)
        c.remove("c")
        c.remove("zzz")
        XCTAssertEqual(c.keys, ["a"])
        XCTAssertEqual(c.count, 1)
        XCTAssertNil(c.get("c"))
    }

    func testCapacityFloor() {
        var c = LRUCache<String>(capacity: 0)
        XCTAssertEqual(c.capacity, 1)
        XCTAssertNil(c.set("x", "one"))
        XCTAssertEqual(c.set("y", "two"), "x")
        XCTAssertEqual(c.get("y"), "two")
        XCTAssertEqual(c.count, 1)
    }
}
