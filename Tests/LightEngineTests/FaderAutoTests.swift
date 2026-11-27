import XCTest
@testable import LightEngine

final class FaderAutoTests: XCTestCase {
    func testAutoStart() {
        XCTAssertEqual(FaderAuto.action(old: 0, new: 0.1, isOn: false, autoStart: true, autoStop: true), .turnOn)
        XCTAssertEqual(FaderAuto.action(old: 0, new: 0.1, isOn: false, autoStart: false, autoStop: true), FaderAutoAction.none)
        XCTAssertEqual(FaderAuto.action(old: 0, new: 0.1, isOn: true, autoStart: true, autoStop: true), FaderAutoAction.none)
        XCTAssertEqual(FaderAuto.action(old: 0.2, new: 0.5, isOn: false, autoStart: true, autoStop: true), FaderAutoAction.none)
    }

    func testAutoStop() {
        XCTAssertEqual(FaderAuto.action(old: 0.4, new: 0, isOn: true, autoStart: true, autoStop: true), .turnOff)
        XCTAssertEqual(FaderAuto.action(old: 0.4, new: -0.1, isOn: true, autoStart: false, autoStop: true), .turnOff)
        XCTAssertEqual(FaderAuto.action(old: 0.4, new: 0, isOn: true, autoStart: true, autoStop: false), FaderAutoAction.none)
        XCTAssertEqual(FaderAuto.action(old: 0, new: 0, isOn: true, autoStart: true, autoStop: true), FaderAutoAction.none)
    }

    func testOutput() {
        XCTAssertEqual(FaderAuto.output(level: 0.7, isOn: true), 0.7)
        XCTAssertEqual(FaderAuto.output(level: 0.7, isOn: false), 0)
        XCTAssertEqual(FaderAuto.output(level: 1.3, isOn: true), 1)
        XCTAssertEqual(FaderAuto.output(level: -0.5, isOn: true), 0)
    }
}
