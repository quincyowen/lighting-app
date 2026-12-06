import XCTest
@testable import LightEngine

final class GoboSlotLabelTests: XCTestCase {
func testLabels() {
        XCTAssertEqual(GoboSlotLabel.label(slot: 0, slots: 8), "Open")
        XCTAssertEqual(GoboSlotLabel.label(slot: 3, slots: 8), "Gobo 3")
        XCTAssertEqual(GoboSlotLabel.label(slot: 9, slots: 8), "Slot 9")
        XCTAssertEqual(GoboSlotLabel.label(slot: -1, slots: 8), "Slot -1")
    }

    func testValueAndSlot() {
        XCTAssertEqual(GoboSlotLabel.slot(forValue: 0, slots: 8), 0)
        XCTAssertEqual(GoboSlotLabel.slot(forValue: 1, slots: 8), 8)
        XCTAssertEqual(GoboSlotLabel.slot(forValue: 0.5, slots: 8), 4)
        XCTAssertEqual(GoboSlotLabel.slot(forValue: 0.5, slots: 0), 0)
        XCTAssertEqual(GoboSlotLabel.value(forSlot: 0, slots: 8), 0.5 / 9, accuracy: 1e-9)
        for s in 0...8 { XCTAssertEqual(GoboSlotLabel.slot(forValue: GoboSlotLabel.value(forSlot: s, slots: 8), slots: 8), s) }
    }
}
