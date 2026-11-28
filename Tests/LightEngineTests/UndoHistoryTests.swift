import XCTest
@testable import LightEngine

final class UndoHistoryTests: XCTestCase {
    func testUndoRedo() {
        var h = UndoHistory<Int>(limit: 2)
        h.record(1)
        h.record(2)
        h.record(3)
        XCTAssertEqual(h.past, [2, 3])
        XCTAssertEqual(h.undo(current: 4), 3)
        XCTAssertEqual(h.undo(current: 3), 2)
        XCTAssertNil(h.undo(current: 2))
        XCTAssertFalse(h.canUndo)
        XCTAssertTrue(h.canRedo)
        XCTAssertEqual(h.redo(current: 2), 3)
        XCTAssertEqual(h.redo(current: 3), 4)
        XCTAssertNil(h.redo(current: 4))
    }

    func testRecordClearsFutureAndLimitFloor() {
        var h = UndoHistory<String>(limit: 0)
        XCTAssertEqual(h.limit, 1)
        h.record("a")
        _ = h.undo(current: "b")
        XCTAssertTrue(h.canRedo)
        h.record("c")
        XCTAssertFalse(h.canRedo)
        XCTAssertEqual(h.past, ["c"])
    }
}
