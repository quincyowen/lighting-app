import XCTest
@testable import LightEngine

final class StrobeRateTests: XCTestCase {
    let r = StrobeRate.Range(dmxLow: 10, dmxHigh: 250, hzLow: 1, hzHigh: 25)

    func testDMX() {
        XCTAssertEqual(StrobeRate.dmx(hz: 1, range: r), 10)
        XCTAssertEqual(StrobeRate.dmx(hz: 25, range: r), 250)
        XCTAssertEqual(StrobeRate.dmx(hz: 13, range: r), 130)
        XCTAssertEqual(StrobeRate.dmx(hz: 99, range: r), 250)
        XCTAssertEqual(StrobeRate.dmx(hz: 0, range: r), 10)
        let down = StrobeRate.Range(dmxLow: 200, dmxHigh: 100, hzLow: 20, hzHigh: 2)
        XCTAssertEqual(StrobeRate.dmx(hz: 11, range: down), 150)
        XCTAssertEqual(StrobeRate.dmx(hz: 5, range: .init(dmxLow: 64, dmxHigh: 64, hzLow: 5, hzHigh: 5)), 64)
    }

    func testHzAndLabel() {
        XCTAssertEqual(StrobeRate.hz(dmx: 130, range: r), 13)
        XCTAssertNil(StrobeRate.hz(dmx: 9, range: r))
        XCTAssertNil(StrobeRate.hz(dmx: 251, range: r))
        XCTAssertEqual(StrobeRate.hz(dmx: 150, range: .init(dmxLow: 200, dmxHigh: 100, hzLow: 20, hzHigh: 2)), 11)
        XCTAssertEqual(StrobeRate.label(hz: 10), "10 Hz")
        XCTAssertEqual(StrobeRate.label(hz: 2.5), "2.5 Hz")
        XCTAssertEqual(StrobeRate.label(hz: 0), "Off")
    }
}
