import XCTest
@testable import LightEngine

final class CueRunLogTests: XCTestCase {
    func testRuns() {
        let r = CueRunLog.runs([("3 Sermon", 600), ("1 Walk-in", 0), ("2 Worship", 120), ("2.5 Prayer", 600)], stop: 2400)
        XCTAssertEqual(r, [CueRun(cue: "1 Walk-in", start: 0, duration: 120),
                           CueRun(cue: "2 Worship", start: 120, duration: 480),
                           CueRun(cue: "3 Sermon", start: 600, duration: 0),
                           CueRun(cue: "2.5 Prayer", start: 600, duration: 1800)])
        XCTAssertEqual(CueRunLog.total(r), 2400)
        let open = CueRunLog.runs([("A", 10), ("B", 25)], stop: nil)
        XCTAssertEqual(open.last, CueRun(cue: "B", start: 25, duration: nil))
        XCTAssertEqual(CueRunLog.total(open), 15)
        XCTAssertEqual(CueRunLog.runs([("A", 10)], stop: 5), [CueRun(cue: "A", start: 10, duration: nil)])
        XCTAssertEqual(CueRunLog.runs([], stop: 5), [])
    }

    func testText() {
        XCTAssertEqual(CueRunLog.text(seconds: 4.6), "0:05")
        XCTAssertEqual(CueRunLog.text(seconds: 750), "12:30")
        XCTAssertEqual(CueRunLog.text(seconds: 3723), "1:02:03")
        XCTAssertEqual(CueRunLog.text(seconds: 3599.4), "59:59")
        XCTAssertEqual(CueRunLog.text(seconds: -3), "0:00")
    }
}
