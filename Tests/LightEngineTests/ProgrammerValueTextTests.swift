import XCTest
@testable import LightEngine

final class ProgrammerValueTextTests: XCTestCase {
func testModes() {
        XCTAssertEqual(ProgrammerValueText.text(0.5, mode: .percent), "50%")
        XCTAssertEqual(ProgrammerValueText.text(0.5, mode: .dmx), "128")
        XCTAssertEqual(ProgrammerValueText.text(0.5, mode: .hex), "80")
        XCTAssertEqual(ProgrammerValueText.text(1, mode: .hex), "FF")
        XCTAssertEqual(ProgrammerValueText.text(0.02, mode: .hex), "05")
    }

    func testClamp() {
        XCTAssertEqual(ProgrammerValueText.text(2, mode: .percent), "100%")
        XCTAssertEqual(ProgrammerValueText.text(-1, mode: .dmx), "0")
        XCTAssertEqual(ProgrammerValueText.text(-1, mode: .hex), "00")
    }
}
