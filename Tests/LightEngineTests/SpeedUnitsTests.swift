import XCTest
@testable import LightEngine

final class SpeedUnitsTests: XCTestCase {
    func testConversions() {
        XCTAssertEqual(SpeedUnits.bpm(hz: 1.5), 90)
        XCTAssertEqual(SpeedUnits.hz(bpm: 90), 1.5)
        XCTAssertEqual(SpeedUnits.seconds(hz: 4), 0.25)
        XCTAssertEqual(SpeedUnits.seconds(hz: 0), 0)
    }

    func testText() {
        XCTAssertEqual(SpeedUnits.text(hz: 2), "2.00 Hz (120 BPM)")
        XCTAssertEqual(SpeedUnits.text(hz: 0.5), "0.50 Hz (30 BPM)")
        XCTAssertEqual(SpeedUnits.text(hz: 0), "Stopped")
        XCTAssertEqual(SpeedUnits.text(hz: -1), "Stopped")
    }
}
