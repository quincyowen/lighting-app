import XCTest
@testable import LightEngine

final class ControlChannelMacroTests: XCTestCase {
    func testSteps() {
        let m = ControlChannelMacro(steps: [.init(value: 0, hold: 1), .init(value: 99, hold: 0), .init(value: 200, hold: 3), .init(value: 50, hold: 0.5)], idle: 10)
        XCTAssertEqual(m.duration, 4.5)
        XCTAssertNil(m.value(at: -0.1))
        XCTAssertEqual(m.value(at: 0), 0)
        XCTAssertEqual(m.value(at: 1), 200)
        XCTAssertEqual(m.value(at: 3.99), 200)
        XCTAssertEqual(m.value(at: 4.2), 50)
        XCTAssertNil(m.value(at: 4.5))
        XCTAssertEqual(m.idle, 10)
    }

    func testHold() {
        let lamp = ControlChannelMacro.hold(230)
        XCTAssertEqual(lamp.duration, 5)
        XCTAssertEqual(lamp.value(at: 4.9), 230)
        XCTAssertNil(lamp.value(at: 5))
        XCTAssertEqual(ControlChannelMacro.hold(1, seconds: 0).duration, 0)
        XCTAssertNil(ControlChannelMacro.hold(1, seconds: 0).value(at: 0))
    }
}
