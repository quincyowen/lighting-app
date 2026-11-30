import XCTest
@testable import LightEngine

final class CueListPrintTests: XCTestCase {
    func testLines() {
        let rows = [["Cue", "Label", "Fade"], ["1", "Walk-in", "3"], ["10.5", "Song", "0.5"], ["2"]]
        XCTAssertEqual(CueListPrint.lines(rows), [
            " Cue  Label    Fade",
            "   1  Walk-in  3",
            "10.5  Song     0.5",
            "   2",
        ])
        XCTAssertEqual(CueListPrint.lines([]), [])
        XCTAssertEqual(CueListPrint.lines([["Ünï", "x"]]), ["Ünï  x"])
    }
}
