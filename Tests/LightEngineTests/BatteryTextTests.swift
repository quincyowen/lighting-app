import XCTest
@testable import LightEngine

final class BatteryTextTests: XCTestCase {
    func testText() {
        XCTAssertEqual(BatteryText.text(percent: 85, charging: false), "85%")
        XCTAssertEqual(BatteryText.text(percent: 19, charging: false), "19% Low")
        XCTAssertEqual(BatteryText.text(percent: 20, charging: false), "20%")
        XCTAssertEqual(BatteryText.text(percent: 10, charging: true), "10% ⚡")
        XCTAssertEqual(BatteryText.text(percent: 140, charging: false), "100%")
        XCTAssertEqual(BatteryText.text(percent: -4, charging: false), "0% Low")
        XCTAssertEqual(BatteryText.text(percent: nil, charging: true), "Battery --")
    }

    func testNeedsCharge() {
        XCTAssertEqual(BatteryText.needsCharge(["Up 3": 15, "Up 1": 50, "Up 2": 49, "Up 4": 90], below: 50), ["Up 2", "Up 3"])
        XCTAssertEqual(BatteryText.needsCharge([:], below: 50), [])
    }
}
