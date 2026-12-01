import XCTest
@testable import LightEngine

final class IntensityTextTests: XCTestCase {
    func testText() {
        XCTAssertEqual(IntensityText.text(1), "FL")
        XCTAssertEqual(IntensityText.text(0.996), "FL")
        XCTAssertEqual(IntensityText.text(0.994), "99")
        XCTAssertEqual(IntensityText.text(0.5), "50")
        XCTAssertEqual(IntensityText.text(-1), "0")
        XCTAssertEqual(IntensityText.text(2), "FL")
    }

    func testParse() {
        XCTAssertEqual(IntensityText.parse(" fl "), 1)
        XCTAssertEqual(IntensityText.parse("50"), 0.5)
        XCTAssertEqual(IntensityText.parse("0"), 0)
        XCTAssertNil(IntensityText.parse("101"))
        XCTAssertNil(IntensityText.parse("x"))
    }
}
