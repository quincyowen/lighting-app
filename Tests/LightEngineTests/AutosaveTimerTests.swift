import XCTest
@testable import LightEngine

final class AutosaveTimerTests: XCTestCase {
    func testDue() {
        XCTAssertFalse(AutosaveTimer.due(lastSave: 0, lastEdit: nil, now: 100, interval: 60))
        XCTAssertFalse(AutosaveTimer.due(lastSave: 50, lastEdit: 40, now: 200, interval: 60))
        XCTAssertFalse(AutosaveTimer.due(lastSave: 0, lastEdit: 10, now: 59, interval: 60))
        XCTAssertTrue(AutosaveTimer.due(lastSave: 0, lastEdit: 10, now: 60, interval: 60))
    }

    func testSettled() {
        XCTAssertFalse(AutosaveTimer.settled(lastSave: 0, lastEdit: 10, now: 12, quiet: 5))
        XCTAssertTrue(AutosaveTimer.settled(lastSave: 0, lastEdit: 10, now: 15, quiet: 5))
        XCTAssertFalse(AutosaveTimer.settled(lastSave: 20, lastEdit: 10, now: 99, quiet: 5))
        XCTAssertFalse(AutosaveTimer.settled(lastSave: 0, lastEdit: nil, now: 99, quiet: 5))
    }
}
