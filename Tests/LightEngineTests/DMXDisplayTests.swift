import XCTest
@testable import LightEngine

final class DMXDisplayTests: XCTestCase {
    func testText() {
        XCTAssertEqual(DMXDisplay.text(0.5, mode: "percent"), "50%")
        XCTAssertEqual(DMXDisplay.text(0.5, mode: "dmx"), "128")
        XCTAssertEqual(DMXDisplay.text(1, mode: "hex"), "FF")
        XCTAssertEqual(DMXDisplay.text(0.04, mode: "hex"), "0A")
        XCTAssertEqual(DMXDisplay.text(1.5, mode: "dmx"), "255")
        XCTAssertEqual(DMXDisplay.text(-1, mode: "percent"), "0%")
        XCTAssertEqual(DMXDisplay.text(0.2, mode: "x"), "")
    }
}
