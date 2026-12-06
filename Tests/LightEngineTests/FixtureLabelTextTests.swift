import XCTest
@testable import LightEngine

final class FixtureLabelTextTests: XCTestCase {
func testNamed() {
        XCTAssertEqual(FixtureLabelText.text(name: "Front Wash 1", typeName: "RGBW Wash", universe: 1, address: 1), "Front Wash 1 (RGBW Wash) U1.001")
        XCTAssertEqual(FixtureLabelText.text(name: " M2 ", typeName: "Spot", universe: 12, address: 345), "M2 (Spot) U12.345")
    }

    func testUnnamedAndOddAddress() {
        XCTAssertEqual(FixtureLabelText.text(name: "  ", typeName: "Spot", universe: 2, address: 22), "Spot U2.022")
        XCTAssertEqual(FixtureLabelText.text(name: "A", typeName: "T", universe: 1, address: -5), "A (T) U1.000")
        XCTAssertEqual(FixtureLabelText.text(name: "A", typeName: "T", universe: 1, address: 1000), "A (T) U1.1000")
    }
}
