import XCTest
@testable import LightEngine

final class LampStrikeTests: XCTestCase {
    func testCycle() {
        var l = LampStrike(strike: 60, cooldown: 300)
        XCTAssertEqual(l.state(at: 0), "off")
        l.lampOff(at: 1)
        XCTAssertEqual(l.state(at: 1), "off")
        l.lampOn(at: 10)
        XCTAssertEqual(l.state(at: 30), "striking")
        XCTAssertEqual(l.state(at: 70), "on")
        l.lampOn(at: 80)
        XCTAssertEqual(l.state(at: 80), "on")
        l.lampOff(at: 100)
        XCTAssertEqual(l.state(at: 200), "cooling")
        l.lampOn(at: 200)
        XCTAssertEqual(l.state(at: 200), "cooling")
        XCTAssertEqual(l.state(at: 400), "off")
        l.lampOn(at: 400)
        XCTAssertEqual(l.state(at: 400), "striking")
    }

    func testZeroTimes() {
        var l = LampStrike(strike: -5, cooldown: 0)
        l.lampOn(at: 0)
        XCTAssertEqual(l.state(at: 0), "on")
        l.lampOff(at: 1)
        XCTAssertEqual(l.state(at: 1), "off")
    }
}
