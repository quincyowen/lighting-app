import XCTest
@testable import LightEngine

final class CueListDiffTests: XCTestCase {
    func testDiff() {
        let old = [DiffCue(number: 1, label: "Walk-in", fade: 3), DiffCue(number: 2, label: "Song", fade: 0), DiffCue(number: 3, label: "Old", fade: 1)]
        let new = [DiffCue(number: 2.5, label: "Song 1", fade: 2), DiffCue(number: 1, label: "Preshow", fade: 5), DiffCue(number: 2, label: "Song", fade: 0)]
        XCTAssertEqual(CueListDiff.diff(old: old, new: new), ["~ 1 label \"Walk-in\" → \"Preshow\", fade 3s → 5s", "+ 2.5 Song 1", "- 3 Old"])
    }

    func testFadeOnlyAndDuplicates() {
        let old = [DiffCue(number: 4, label: "A", fade: 0.5), DiffCue(number: 4, label: "B", fade: 9)]
        let new = [DiffCue(number: 4, label: "A", fade: 2)]
        XCTAssertEqual(CueListDiff.diff(old: old, new: new), ["~ 4 fade 0.5s → 2s"])
        XCTAssertEqual(CueListDiff.diff(old: new, new: new), [])
        XCTAssertEqual(CueListDiff.text(1.25), "1.25")
    }
}
