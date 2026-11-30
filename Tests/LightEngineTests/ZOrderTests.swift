import XCTest
@testable import LightEngine

final class ZOrderTests: XCTestCase {
    private let order = ["a", "b", "c", "d"]

    func testForward() {
        XCTAssertEqual(ZOrder.forward(order, selected: ["a", "c"]), ["b", "a", "d", "c"])
        XCTAssertEqual(ZOrder.forward(order, selected: ["c", "d"]), order)
        XCTAssertEqual(ZOrder.forward(["a"], selected: ["a"]), ["a"])
    }

    func testBackward() {
        XCTAssertEqual(ZOrder.backward(order, selected: ["b", "d"]), ["b", "a", "d", "c"])
        XCTAssertEqual(ZOrder.backward(order, selected: ["a", "b"]), order)
    }

    func testFrontAndBack() {
        XCTAssertEqual(ZOrder.toFront(order, selected: ["b", "a"]), ["c", "d", "a", "b"])
        XCTAssertEqual(ZOrder.toBack(order, selected: ["d", "b"]), ["b", "d", "a", "c"])
        XCTAssertEqual(ZOrder.toFront([], selected: ["x"]), [])
    }
}
