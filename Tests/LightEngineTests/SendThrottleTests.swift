import XCTest
@testable import LightEngine

final class SendThrottleTests: XCTestCase {
    func testShouldSend() {
        XCTAssertTrue(SendThrottle.shouldSend(lastSent: nil, now: 0, minInterval: 0.025, changed: false, keepAlive: 1))
        XCTAssertFalse(SendThrottle.shouldSend(lastSent: 0, now: 0.01, minInterval: 0.025, changed: true, keepAlive: 1))
        XCTAssertTrue(SendThrottle.shouldSend(lastSent: 0, now: 0.03, minInterval: 0.025, changed: true, keepAlive: 1))
        XCTAssertFalse(SendThrottle.shouldSend(lastSent: 0, now: 0.5, minInterval: 0.025, changed: false, keepAlive: 1))
        XCTAssertTrue(SendThrottle.shouldSend(lastSent: 0, now: 1, minInterval: 0.025, changed: false, keepAlive: 1))
    }
}
