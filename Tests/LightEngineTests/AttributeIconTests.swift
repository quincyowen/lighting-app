import XCTest
@testable import LightEngine

final class AttributeIconTests: XCTestCase {
    func testSymbol() {
        XCTAssertEqual(AttributeIcon.symbol("Dimmer"), "sun.max")
        XCTAssertEqual(AttributeIcon.symbol("Tilt Fine"), "move.3d")
        XCTAssertEqual(AttributeIcon.symbol("Colour Wheel"), "paintpalette")
        XCTAssertEqual(AttributeIcon.symbol("Gobo Rotation"), "circle.grid.cross")
        XCTAssertEqual(AttributeIcon.symbol("IRIS"), "scope")
        XCTAssertEqual(AttributeIcon.symbol("Shutter"), "bolt")
        XCTAssertEqual(AttributeIcon.symbol("Frost"), "slider.horizontal.3")
        XCTAssertEqual(AttributeIcon.symbol("Position Speed"), "move.3d")
        XCTAssertEqual(AttributeIcon.symbol("Pan Dim Speed"), "sun.max")
    }
}
