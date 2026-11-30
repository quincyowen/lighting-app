import XCTest
@testable import LightEngine

final class GoboShakeTests: XCTestCase {
    private let ranges = [
        CapabilityRange(name: "Open", dmxFrom: 0, dmxTo: 9, wheelSlot: "Open", kind: "gobo"),
        CapabilityRange(name: "Dots", dmxFrom: 10, dmxTo: 19, wheelSlot: "Dots", kind: "gobo"),
        CapabilityRange(name: "Spin", dmxFrom: 20, dmxTo: 99, kind: "wheelSpin"),
        CapabilityRange(name: "Open shake", dmxFrom: 100, dmxTo: 109, wheelSlot: "Open", kind: "goboShake"),
        CapabilityRange(name: "Dots shake", dmxFrom: 110, dmxTo: 129, wheelSlot: "Dots", kind: "goboShake"),
    ]

    func testDMXForSlotAndShake() {
        XCTAssertEqual(GoboShake.dmx(ranges, slot: "dots", shake: 0), 14)
        XCTAssertEqual(GoboShake.dmx(ranges, slot: "Dots", shake: 1), 129)
        XCTAssertEqual(GoboShake.dmx(ranges, slot: "Dots", shake: 0.5), 120)
        XCTAssertEqual(GoboShake.dmx(ranges, slot: "Open", shake: 0.25), 102)
        XCTAssertEqual(GoboShake.dmx(ranges, slot: "Dots", shake: 7), 129)
        XCTAssertNil(GoboShake.dmx(ranges, slot: "Star", shake: 0))
    }

    func testReadBack() {
        XCTAssertEqual(GoboShake.slot(ranges, value: 115), "Dots")
        XCTAssertEqual(GoboShake.slot(ranges, value: 5), "Open")
        XCTAssertNil(GoboShake.slot(ranges, value: 50))
        XCTAssertEqual(GoboShake.shake(ranges, value: 129), 1, accuracy: 1e-9)
        XCTAssertEqual(GoboShake.shake(ranges, value: 110), 0, accuracy: 1e-9)
        XCTAssertEqual(GoboShake.shake(ranges, value: 103), 3.0 / 9.0, accuracy: 1e-9)
        XCTAssertEqual(GoboShake.shake(ranges, value: 5), 0)
        XCTAssertEqual(GoboShake.shake(ranges, value: 50), 0)
    }
}
