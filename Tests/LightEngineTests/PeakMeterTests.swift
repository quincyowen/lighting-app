import XCTest
@testable import LightEngine

final class PeakMeterTests: XCTestCase {
    func testHoldAndFall() {
        var m = PeakMeter(holdSeconds: 1, fallPerSecond: 0.5)
        XCTAssertEqual(m.update(level: 0.8, dt: 0.1), 0.8, accuracy: 1e-9)
        XCTAssertEqual(m.update(level: 0.2, dt: 0.5), 0.8, accuracy: 1e-9)
        XCTAssertEqual(m.update(level: 0.2, dt: 0.7), 0.7, accuracy: 1e-9)
        XCTAssertEqual(m.update(level: 0.2, dt: 2), 0.2, accuracy: 1e-9)
        XCTAssertEqual(m.update(level: 0.9, dt: 0), 0.9, accuracy: 1e-9)
        XCTAssertEqual(m.update(level: 5, dt: 0.1), 1, accuracy: 1e-9)
        XCTAssertEqual(m.peak, 1, accuracy: 1e-9)
    }

    func testNoHold() {
        var m = PeakMeter(holdSeconds: 0, fallPerSecond: 1)
        _ = m.update(level: 1, dt: 0)
        XCTAssertEqual(m.update(level: 0, dt: 0.25), 0.75, accuracy: 1e-9)
        XCTAssertEqual(m.update(level: 0, dt: -1), 0.75, accuracy: 1e-9)
    }
}
