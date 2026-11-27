import XCTest
@testable import LightEngine

final class CountdownTests: XCTestCase {
    func testRemaining() {
        XCTAssertEqual(Countdown.remaining(target: 100, now: 40), 60)
        XCTAssertEqual(Countdown.remaining(target: 100, now: 140), 0)
    }

    func testLabel() {
        XCTAssertEqual(Countdown.label(seconds: 0), "0:00")
        XCTAssertEqual(Countdown.label(seconds: 59.2), "1:00")
        XCTAssertEqual(Countdown.label(seconds: 61), "1:01")
        XCTAssertEqual(Countdown.label(seconds: 600), "10:00")
        XCTAssertEqual(Countdown.label(seconds: 3600), "1:00:00")
        XCTAssertEqual(Countdown.label(seconds: 3725.5), "1:02:06")
        XCTAssertEqual(Countdown.label(seconds: -5), "0:00")
        XCTAssertEqual(Countdown.stopwatchLabel(elapsed: 59.9), "0:59")
        XCTAssertEqual(Countdown.stopwatchLabel(elapsed: 3661), "1:01:01")
    }

    func testHitZero() {
        XCTAssertTrue(Countdown.didHitZero(previousNow: 9.5, now: 10.2, target: 10))
        XCTAssertTrue(Countdown.didHitZero(previousNow: 9.5, now: 10, target: 10))
        XCTAssertFalse(Countdown.didHitZero(previousNow: 10.2, now: 11, target: 10))
        XCTAssertFalse(Countdown.didHitZero(previousNow: 9, now: 9.9, target: 10))
    }
}
