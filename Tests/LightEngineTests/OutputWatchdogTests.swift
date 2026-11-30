import XCTest
@testable import LightEngine

final class OutputWatchdogTests: XCTestCase {
    func testStates() {
        var w = OutputWatchdog(timeout: 0.5)
        XCTAssertEqual(w.state(at: 0), "waiting")
        XCTAssertEqual(w.action(at: 0, hold: 5), "blackout")
        w.frame(at: 10)
        w.frame(at: 9)
        XCTAssertEqual(w.state(at: 10.5), "live")
        XCTAssertEqual(w.state(at: 10.6), "stale")
        XCTAssertEqual(w.action(at: 10.2, hold: 2), "output")
        XCTAssertEqual(w.action(at: 12.5, hold: 2), "hold")
        XCTAssertEqual(w.action(at: 12.6, hold: 2), "blackout")
        XCTAssertEqual(w.action(at: 10.6, hold: -1), "blackout")
    }
}
