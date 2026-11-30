import XCTest
@testable import LightEngine

final class GoboWheelTests: XCTestCase {
    func testValueAndSlot() {
        XCTAssertEqual(GoboWheel.value(slot: 0, slots: 8, low: 0, high: 127), 8)
        XCTAssertEqual(GoboWheel.value(slot: 7, slots: 8, low: 0, high: 127), 120)
        XCTAssertNil(GoboWheel.value(slot: 8, slots: 8, low: 0, high: 127))
        XCTAssertEqual(GoboWheel.value(slot: 3, slots: 4, low: 0, high: 255), 224)
        XCTAssertNil(GoboWheel.value(slot: 0, slots: 0, low: 0, high: 127))
        XCTAssertEqual(GoboWheel.slot(forValue: 0, slots: 8, low: 0, high: 127), 0)
        XCTAssertEqual(GoboWheel.slot(forValue: 15, slots: 8, low: 0, high: 127), 0)
        XCTAssertEqual(GoboWheel.slot(forValue: 16, slots: 8, low: 0, high: 127), 1)
        XCTAssertEqual(GoboWheel.slot(forValue: 127, slots: 8, low: 0, high: 127), 7)
        XCTAssertNil(GoboWheel.slot(forValue: 128, slots: 8, low: 0, high: 127))
        XCTAssertEqual(GoboWheel.slot(forValue: 255, slots: 4, low: 0, high: 255), 3)
    }

    func testNext() {
        XCTAssertEqual(GoboWheel.next(7, slots: 8, step: 1), 0)
        XCTAssertEqual(GoboWheel.next(0, slots: 8, step: -1), 7)
        XCTAssertEqual(GoboWheel.next(2, slots: 8, step: -11), 7)
        XCTAssertEqual(GoboWheel.next(3, slots: 0, step: 1), 0)
    }
}
