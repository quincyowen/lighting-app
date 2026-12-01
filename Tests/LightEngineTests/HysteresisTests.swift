import XCTest
@testable import LightEngine

final class HysteresisTests: XCTestCase {
    func testSwitch() {
        var h = Hysteresis(low: 0.3, high: 0.7)
        XCTAssertEqual([0.5, 0.7, 0.5, 0.31, 0.3, 0.5, 0.9].map { h.update($0) }, [false, true, true, true, false, false, true])
        var on = Hysteresis(low: 0.2, high: 0.8, isOn: true)
        XCTAssertTrue(on.update(0.5))
        XCTAssertFalse(on.update(0.1))
        XCTAssertFalse(on.isOn)
    }
}
