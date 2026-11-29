import XCTest
@testable import LightEngine

final class SACNSourceTrackerTests: XCTestCase {
    func testActiveAndTimeout() {
        var t = SACNSourceTracker()
        t.receive(source: "desk", universe: 1, priority: 100, terminated: false, time: 0)
        t.receive(source: "backup", universe: 1, priority: 100, terminated: false, time: 1)
        t.receive(source: "other", universe: 2, priority: 100, terminated: false, time: 1)
        XCTAssertEqual(t.activeSources(universe: 1, time: 2.5), ["backup", "desk"])
        XCTAssertEqual(t.activeSources(universe: 1, time: 2.6), ["backup"])
        XCTAssertEqual(t.activeSources(universe: 3, time: 0), [])
    }

    func testWinnersAndTerminate() {
        var t = SACNSourceTracker()
        t.receive(source: "desk", universe: 1, priority: 100, terminated: false, time: 0)
        t.receive(source: "override", universe: 1, priority: 150, terminated: false, time: 0)
        t.receive(source: "big", universe: 1, priority: 900, terminated: false, time: 0)
        XCTAssertEqual(t.winners(universe: 1, time: 1), ["big"])
        t.receive(source: "override", universe: 1, priority: 200, terminated: false, time: 1)
        XCTAssertEqual(t.winners(universe: 1, time: 1), ["big", "override"])
        t.receive(source: "big", universe: 1, priority: 0, terminated: true, time: 1)
        t.receive(source: "override", universe: 1, priority: 0, terminated: true, time: 1)
        XCTAssertEqual(t.winners(universe: 1, time: 1), ["desk"])
        XCTAssertEqual(t.winners(universe: 1, time: 9), [])
    }
}
