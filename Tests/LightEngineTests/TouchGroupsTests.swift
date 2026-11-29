import XCTest
@testable import LightEngine

final class TouchGroupsTests: XCTestCase {
    func testTouches() {
        let a = TouchGroups.Box(id: "a", x: 0, y: 0, w: 10, h: 10)
        XCTAssertTrue(TouchGroups.touches(a, .init(id: "b", x: 10, y: 0, w: 10, h: 10)))
        XCTAssertFalse(TouchGroups.touches(a, .init(id: "c", x: 10, y: 10, w: 5, h: 5)))
        XCTAssertTrue(TouchGroups.touches(a, .init(id: "o", x: 2, y: 2, w: 3, h: 3)))
        XCTAssertFalse(TouchGroups.touches(a, .init(id: "f", x: 11, y: 0, w: 5, h: 5)))
    }

    func testGroups() {
        let boxes: [TouchGroups.Box] = [
            .init(id: "a", x: 0, y: 0, w: 10, h: 10), .init(id: "b", x: 10, y: 0, w: 10, h: 10),
            .init(id: "c", x: 20, y: 10, w: 5, h: 5), .init(id: "d", x: 30, y: 0, w: 5, h: 5),
            .init(id: "e", x: 22, y: 15, w: 5, h: 5)]
        XCTAssertEqual(TouchGroups.groups(boxes), [["a", "b"], ["c", "e"], ["d"]])
        XCTAssertEqual(TouchGroups.groups([]), [])
    }
}
