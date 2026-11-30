import XCTest
@testable import LightEngine

final class MacroScheduleTests: XCTestCase {
    func testWaitsAccumulate() {
        let lines = [MacroLine(command: "Go Seq 1", wait: 2), MacroLine(command: " Go Seq 2 ", wait: 0.5), MacroLine(command: "Off Seq 1", wait: 0)]
        XCTAssertEqual(MacroSchedule.plan(lines), [
            MacroStep(segment: 0, time: 0, command: "Go Seq 1"),
            MacroStep(segment: 0, time: 2, command: "Go Seq 2"),
            MacroStep(segment: 0, time: 2.5, command: "Off Seq 1"),
        ])
    }

    func testGoWaitStartsNewSegment() {
        let lines = [MacroLine(command: "A", wait: nil), MacroLine(command: "B", wait: 3), MacroLine(command: "C", wait: -4), MacroLine(command: "D", wait: 1)]
        XCTAssertEqual(MacroSchedule.plan(lines).map { "\($0.segment)@\($0.time) \($0.command)" }, ["0@0.0 A", "1@0.0 B", "1@3.0 C", "1@3.0 D"])
    }

    func testCommentsAndBlanksSkipped() {
        let lines = [MacroLine(command: "// note", wait: nil), MacroLine(command: "  ", wait: 5), MacroLine(command: "A", wait: 1), MacroLine(command: "B", wait: nil)]
        XCTAssertEqual(MacroSchedule.plan(lines), [MacroStep(segment: 0, time: 0, command: "A"), MacroStep(segment: 0, time: 1, command: "B")])
        XCTAssertEqual(MacroSchedule.plan([]), [])
    }
}
