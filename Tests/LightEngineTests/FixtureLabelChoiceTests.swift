import XCTest
@testable import LightEngine

final class FixtureLabelChoiceTests: XCTestCase {
    func testAddressText() {
        XCTAssertEqual(FixtureLabelChoice.addressText(universe: 2, address: 45), "2.045")
        XCTAssertEqual(FixtureLabelChoice.addressText(universe: 1, address: 512), "1.512")
        XCTAssertEqual(FixtureLabelChoice.addressText(universe: 0, address: 1), "unpatched")
        XCTAssertEqual(FixtureLabelChoice.addressText(universe: 1, address: 513), "unpatched")
    }

    func testFixedModes() {
        XCTAssertNil(FixtureLabelChoice.label(mode: .none, name: "Wash 1", id: "W1", universe: 1, address: 1, pixelSize: 50, selected: true))
        XCTAssertEqual(FixtureLabelChoice.label(mode: .name, name: " Wash 1 ", id: "W1", universe: 1, address: 1, pixelSize: 1, selected: false), "Wash 1")
        XCTAssertEqual(FixtureLabelChoice.label(mode: .name, name: "  ", id: "W1", universe: 1, address: 1, pixelSize: 1, selected: false), "W1")
        XCTAssertEqual(FixtureLabelChoice.label(mode: .address, name: "Wash 1", id: "W1", universe: 3, address: 7, pixelSize: 1, selected: false), "3.007")
        XCTAssertEqual(FixtureLabelChoice.label(mode: .id, name: "Wash 1", id: "W1", universe: 1, address: 1, pixelSize: 1, selected: false), "W1")
        XCTAssertEqual(FixtureLabelMode.allCases, [.none, .name, .address, .id, .auto])
    }

    func testAutoBySize() {
        XCTAssertNil(FixtureLabelChoice.label(mode: .auto, name: "Wash 1", id: "W1", universe: 1, address: 1, pixelSize: 5, selected: false))
        XCTAssertEqual(FixtureLabelChoice.label(mode: .auto, name: "Wash 1", id: "W1", universe: 1, address: 1, pixelSize: 6, selected: false), "W1")
        XCTAssertEqual(FixtureLabelChoice.label(mode: .auto, name: "Wash 1", id: "W1", universe: 1, address: 1, pixelSize: 14, selected: false), "Wash 1")
        XCTAssertEqual(FixtureLabelChoice.label(mode: .auto, name: "Wash 1", id: "W1", universe: 1, address: 1, pixelSize: 2, selected: true), "Wash 1")
    }
}
