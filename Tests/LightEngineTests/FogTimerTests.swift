import XCTest
@testable import LightEngine

final class FogTimerTests: XCTestCase {
    func testOutput() {
        let t = FogTimer(interval: 60, duration: 5, level: 0.4)
        XCTAssertEqual(t.output(elapsed: 0), 0.4)
        XCTAssertEqual(t.output(elapsed: 4.9), 0.4)
        XCTAssertEqual(t.output(elapsed: 5), 0)
        XCTAssertEqual(t.output(elapsed: 61), 0.4)
        XCTAssertEqual(t.output(elapsed: -1), 0)
        XCTAssertEqual(FogTimer(interval: 10, duration: 30, level: 2).output(elapsed: 9.99), 1)
        XCTAssertEqual(FogTimer(interval: 0, duration: 5, level: 1).output(elapsed: 1), 0)
        XCTAssertEqual(FogTimer(interval: 10, duration: 0, level: 1).output(elapsed: 1), 0)
    }

    func testNextBurst() {
        let t = FogTimer(interval: 60, duration: 5, level: 1)
        XCTAssertEqual(t.nextBurst(after: 0), 60)
        XCTAssertEqual(t.nextBurst(after: 59.5), 60)
        XCTAssertEqual(t.nextBurst(after: 60), 120)
        XCTAssertEqual(t.nextBurst(after: -3), 0)
        XCTAssertEqual(FogTimer(interval: 0, duration: 1, level: 1).nextBurst(after: 1), .infinity)
    }
}
