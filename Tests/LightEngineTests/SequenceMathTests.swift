import XCTest
@testable import LightEngine

final class SequenceMathTests: XCTestCase {
    private func check(_ p: SequencePosition, _ step: Int, _ previous: Int?, _ mix: Double, _ finished: Bool, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(p.step, step, "step", file: file, line: line)
        XCTAssertEqual(p.previous, previous, "previous", file: file, line: line)
        XCTAssertEqual(p.mix, mix, accuracy: 1e-9, "mix", file: file, line: line)
        XCTAssertEqual(p.finished, finished, "finished", file: file, line: line)
    }

    private func twoStep(repeatCount: Int? = nil) -> Sequence {
        Sequence(id: "s", steps: [SequenceStep(presetID: "A", hold: 2, fade: 1), SequenceStep(presetID: "B", hold: 2, fade: 1)], timing: .seconds, repeatCount: repeatCount)
    }

    func testCycleLength() {
        XCTAssertEqual(SequenceMath.cycleLength(twoStep()), 6, accuracy: 1e-9)
    }

    func testFirstPass() {
        let s = twoStep()
        check(SequenceMath.position(of: s, elapsed: -1), 0, nil, 1, false)
        check(SequenceMath.position(of: s, elapsed: 0), 0, nil, 1, false)
        check(SequenceMath.position(of: s, elapsed: 0.5), 0, nil, 1, false)
        check(SequenceMath.position(of: s, elapsed: 2.9), 0, nil, 1, false)
        check(SequenceMath.position(of: s, elapsed: 3), 1, 0, 0, false)
        check(SequenceMath.position(of: s, elapsed: 3.5), 1, 0, 0.5, false)
        check(SequenceMath.position(of: s, elapsed: 4.5), 1, 0, 1, false)
    }

    func testWrapsForever() {
        check(SequenceMath.position(of: twoStep(), elapsed: 6.25), 0, 1, 0.25, false)
    }

    func testRepeatCount() {
        check(SequenceMath.position(of: twoStep(repeatCount: 1), elapsed: 6.25), 1, nil, 1, true)
        check(SequenceMath.position(of: twoStep(repeatCount: 2), elapsed: 6.25), 0, 1, 0.25, false)
        check(SequenceMath.position(of: twoStep(repeatCount: 2), elapsed: 11.9), 1, 0, 1, false)
        check(SequenceMath.position(of: twoStep(repeatCount: 2), elapsed: 12), 1, nil, 1, true)
    }

    func testRainbowZeroHold() {
        let s = Sequence(id: "r", steps: ["r", "g", "b"].map { SequenceStep(presetID: $0, hold: 0, fade: 4) }, timing: .seconds)
        check(SequenceMath.position(of: s, elapsed: 6), 1, 0, 0.5, false)
        check(SequenceMath.position(of: s, elapsed: 13), 0, 2, 0.25, false)
    }

    func testNoFadeAndEmpty() {
        let s = Sequence(id: "n", steps: [SequenceStep(presetID: "A", hold: 1), SequenceStep(presetID: "B", hold: 1)], timing: .seconds)
        check(SequenceMath.position(of: s, elapsed: 1.5), 1, 0, 1, false)
        check(SequenceMath.position(of: Sequence(id: "e", steps: []), elapsed: 3), 0, nil, 1, true)
    }

    func testOldFilesDecode() throws {
        let json = #"{"id":"s","name":"s","steps":[{"presetID":"p","hold":1}],"timing":"seconds"}"#
        let s = try JSONDecoder().decode(Sequence.self, from: Data(json.utf8))
        XCTAssertEqual(s.steps.first?.fade, 0)
        XCTAssertNil(s.repeatCount)
        XCTAssertFalse(s.freezeOnCompletion)
        XCTAssertEqual(s.timing, .seconds)
    }
}