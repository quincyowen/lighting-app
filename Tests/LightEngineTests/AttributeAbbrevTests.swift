import XCTest
@testable import LightEngine

final class AttributeAbbrevTests: XCTestCase {
    func testAbbrev() {
        XCTAssertEqual(AttributeAbbrev.abbrev("Dimmer"), "Dim")
        XCTAssertEqual(AttributeAbbrev.abbrev(" PAN "), "Pan")
        XCTAssertEqual(AttributeAbbrev.abbrev("Pan Fine"), "Panf")
        XCTAssertEqual(AttributeAbbrev.abbrev("Tilt fine"), "Tltf")
        XCTAssertEqual(AttributeAbbrev.abbrev("Color Wheel"), "Colo")
        XCTAssertEqual(AttributeAbbrev.abbrev("Iris"), "Iris")
        XCTAssertEqual(AttributeAbbrev.abbrev("UV"), "UV")
        XCTAssertEqual(AttributeAbbrev.abbrev("  "), "")
    }
}
