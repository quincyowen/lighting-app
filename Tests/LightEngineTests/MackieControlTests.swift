import XCTest
@testable import LightEngine

final class MackieControlTests: XCTestCase {
    func testLCD() {
        XCTAssertEqual(MackieControl.lcd(offset: 0, text: "Hi"), [0xF0, 0, 0, 0x66, 0x14, 0x12, 0, 0x48, 0x69, 0xF7])
        XCTAssertEqual(MackieControl.lcd(offset: 110, text: "ABCD"), [0xF0, 0, 0, 0x66, 0x14, 0x12, 110, 0x41, 0x42, 0xF7])
        XCTAssertEqual(MackieControl.lcd(offset: 5, text: "é\n"), [0xF0, 0, 0, 0x66, 0x14, 0x12, 5, 0x3F, 0x3F, 0xF7])
        XCTAssertNil(MackieControl.lcd(offset: 112, text: "x"))
        XCTAssertNil(MackieControl.lcd(offset: -1, text: "x"))
    }

    func testStrip() {
        XCTAssertEqual(MackieControl.strip(channel: 2, row: 1, text: "Wash"), [0xF0, 0, 0, 0x66, 0x14, 0x12, 70] + Array("Wash   ".utf8) + [0xF7])
        XCTAssertEqual(MackieControl.strip(channel: 0, row: 0, text: "Front Wash"), [0xF0, 0, 0, 0x66, 0x14, 0x12, 0] + Array("Front W".utf8) + [0xF7])
        XCTAssertNil(MackieControl.strip(channel: 8, row: 0, text: "x"))
        XCTAssertNil(MackieControl.strip(channel: 0, row: 2, text: "x"))
    }

    func testRingAndButtons() {
        XCTAssertEqual(MackieControl.vpotRing(channel: 3, mode: 2, position: 6, center: true), [0xB0, 0x33, 0x66])
        XCTAssertEqual(MackieControl.vpotRing(channel: 0, mode: 0, position: 0, center: false), [0xB0, 0x30, 0x00])
        XCTAssertNil(MackieControl.vpotRing(channel: 0, mode: 4, position: 0, center: false))
        XCTAssertNil(MackieControl.vpotRing(channel: 0, mode: 0, position: 12, center: false))
        XCTAssertEqual(MackieControl.buttonLED(note: 0x5E, state: 1), [0x90, 0x5E, 0x7F])
        XCTAssertEqual(MackieControl.buttonLED(note: 0xDE, state: 2), [0x90, 0x5E, 0x01])
        XCTAssertEqual(MackieControl.buttonLED(note: 0x10, state: 9), [0x90, 0x10, 0x00])
    }
}
