import XCTest
@testable import LightEngine

final class PadNoteGridTests: XCTestCase {
    func testLaunchpad() {
        XCTAssertEqual(PadNoteGrid.note(layout: "Launchpad", row: 0, col: 0), 11)
        XCTAssertEqual(PadNoteGrid.note(layout: "launchpad", row: 7, col: 7), 88)
        XCTAssertEqual(PadNoteGrid.cell(layout: "launchpad", note: 53), [4, 2])
        XCTAssertNil(PadNoteGrid.cell(layout: "launchpad", note: 19))
        XCTAssertNil(PadNoteGrid.cell(layout: "launchpad", note: 20))
        XCTAssertNil(PadNoteGrid.cell(layout: "launchpad", note: 89))
    }

    func testAPCMini() {
        XCTAssertEqual(PadNoteGrid.note(layout: "APCmini", row: 1, col: 2), 10)
        XCTAssertEqual(PadNoteGrid.cell(layout: "apcmini", note: 63), [7, 7])
        XCTAssertNil(PadNoteGrid.cell(layout: "apcmini", note: 64))
    }

    func testBadInput() {
        XCTAssertNil(PadNoteGrid.note(layout: "launchpad", row: 8, col: 0))
        XCTAssertNil(PadNoteGrid.note(layout: "apcmini", row: 0, col: -1))
        XCTAssertNil(PadNoteGrid.note(layout: "push", row: 0, col: 0))
        XCTAssertNil(PadNoteGrid.cell(layout: "push", note: 11))
        for n in [11, 18, 45, 81, 88] {
            let c = PadNoteGrid.cell(layout: "launchpad", note: n)!
            XCTAssertEqual(PadNoteGrid.note(layout: "launchpad", row: c[0], col: c[1]), n)
        }
    }
}
