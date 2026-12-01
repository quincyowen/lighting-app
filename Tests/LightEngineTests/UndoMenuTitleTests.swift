import XCTest
@testable import LightEngine

final class UndoMenuTitleTests: XCTestCase {
    func testTitles() {
        XCTAssertEqual(UndoMenuTitle.undo(["Patch", " Move Fixtures "]), "Undo Move Fixtures")
        XCTAssertEqual(UndoMenuTitle.undo([]), "Can't Undo")
        XCTAssertEqual(UndoMenuTitle.undo(["Patch", "  "]), "Can't Undo")
        XCTAssertEqual(UndoMenuTitle.redo(["Store Cue"]), "Redo Store Cue")
        XCTAssertEqual(UndoMenuTitle.redo([]), "Can't Redo")
    }
}
