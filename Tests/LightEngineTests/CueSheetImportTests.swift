import XCTest
@testable import LightEngine

final class CueSheetImportTests: XCTestCase {
    func testImport() {
        let rows = [
            [" Name ", "CUE", "Fade"],
            ["Walk-in", "1", "3"],
            ["Song 1", "2.5", ""],
            ["", "", ""],
            ["Oops", "x", "1"],
            ["Bad fade", "4", "slow"],
            ["Again", "2.50", "1"],
            ["Opener", "0.5", "2"],
        ]
        let r = CueSheetImport.parse(rows)!
        XCTAssertEqual(r.cues, [ImportedCue(number: 0.5, label: "Opener", fade: 2), ImportedCue(number: 1, label: "Walk-in", fade: 3), ImportedCue(number: 2.5, label: "Song 1", fade: 0)])
        XCTAssertEqual(r.errors, ["row 5: bad cue number", "row 6: bad fade", "row 7: duplicate cue 2.50"])
    }

    func testHeaderRules() {
        XCTAssertNil(CueSheetImport.parse([]))
        XCTAssertNil(CueSheetImport.parse([["label", "fade"], ["a", "1"]]))
        XCTAssertEqual(CueSheetImport.parse([["number"], ["7"]]), CueSheetResult(cues: [ImportedCue(number: 7, label: "", fade: 0)], errors: []))
    }
}
