import XCTest
@testable import LightEngine

final class ModeLabelTests: XCTestCase {
    func testLabel() {
        XCTAssertEqual(ModeLabel.label(mode: "Standard", channels: 16), "Standard (16ch)")
        XCTAssertEqual(ModeLabel.label(mode: " Basic ", channels: 8), "Basic (8ch)")
        XCTAssertEqual(ModeLabel.label(mode: "  ", channels: 8), "8ch")
        XCTAssertEqual(ModeLabel.label(mode: "Basic", channels: 0), "Basic")
        XCTAssertEqual(ModeLabel.label(mode: "", channels: -2), "?")
    }
}
