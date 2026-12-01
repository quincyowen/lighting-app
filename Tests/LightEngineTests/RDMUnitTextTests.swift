import XCTest
@testable import LightEngine

final class RDMUnitTextTests: XCTestCase {
    func testSymbol() {
        XCTAssertEqual(RDMUnitText.symbol(1), "°C")
        XCTAssertEqual(RDMUnitText.symbol(4), "V AC")
        XCTAssertEqual(RDMUnitText.symbol(9), "Ω")
        XCTAssertEqual(RDMUnitText.symbol(10), "W")
        XCTAssertEqual(RDMUnitText.symbol(11), "?")
        XCTAssertEqual(RDMUnitText.symbol(-1), "?")
    }

    func testText() {
        XCTAssertEqual(RDMUnitText.text(value: 42, unit: 1), "42 °C")
        XCTAssertEqual(RDMUnitText.text(value: 120, unit: 4), "120 V AC")
        XCTAssertEqual(RDMUnitText.text(value: 7, unit: 0), "7")
        XCTAssertEqual(RDMUnitText.text(value: -3, unit: 99), "-3 ?")
    }
}
