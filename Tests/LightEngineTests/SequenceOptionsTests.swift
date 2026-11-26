import XCTest
@testable import LightEngine

final class SequenceOptionsTests: XCTestCase {
    func testStepOrder() {
        XCTAssertEqual(SequenceMath.stepOrder(count: 3, pass: 0, backwards: false, autoreverse: false), [0, 1, 2])
        XCTAssertEqual(SequenceMath.stepOrder(count: 3, pass: 1, backwards: false, autoreverse: false), [0, 1, 2])
        XCTAssertEqual(SequenceMath.stepOrder(count: 3, pass: 0, backwards: true, autoreverse: false), [2, 1, 0])
        XCTAssertEqual(SequenceMath.stepOrder(count: 3, pass: 1, backwards: false, autoreverse: true), [2, 1, 0])
        XCTAssertEqual(SequenceMath.stepOrder(count: 3, pass: 2, backwards: false, autoreverse: true), [0, 1, 2])
        XCTAssertEqual(SequenceMath.stepOrder(count: 3, pass: 1, backwards: true, autoreverse: true), [0, 1, 2])
        XCTAssertEqual(SequenceMath.stepOrder(count: 0, pass: 0, backwards: false, autoreverse: false), [])
    }

    func testSpeedRate() {
        XCTAssertEqual(SequenceMath.scaledElapsed(3, speedRate: 2), 6, accuracy: 1e-9)
        XCTAssertEqual(SequenceMath.scaledElapsed(3, speedRate: 0.5), 1.5, accuracy: 1e-9)
        XCTAssertEqual(SequenceMath.scaledElapsed(3, speedRate: 0), 0, accuracy: 1e-9)
        XCTAssertEqual(SequenceMath.scaledElapsed(3, speedRate: -1), 0, accuracy: 1e-9)
    }

    func testReverseAndDecode() throws {
        let s = Sequence(id: "s", steps: [SequenceStep(presetID: "A"), SequenceStep(presetID: "B"), SequenceStep(presetID: "C")])
        XCTAssertEqual(SequenceMath.reversedSteps(s).steps.map(\.presetID), ["C", "B", "A"])
        let json = #"{"id":"s","name":"s","steps":[],"timing":"seconds"}"#
        let d = try JSONDecoder().decode(Sequence.self, from: Data(json.utf8))
        XCTAssertFalse(d.backwards)
        XCTAssertFalse(d.autoreverse)
        XCTAssertEqual(d.speedRate, 1)
    }
}