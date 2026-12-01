import XCTest
@testable import LightEngine

final class WattsTextTests: XCTestCase {
    func testText() {
        XCTAssertEqual(WattsText.text(750), "750 W")
        XCTAssertEqual(WattsText.text(999.4), "999 W")
        XCTAssertEqual(WattsText.text(999.6), "1.0 kW")
        XCTAssertEqual(WattsText.text(1500), "1.5 kW")
        XCTAssertEqual(WattsText.text(12345), "12 kW")
        XCTAssertEqual(WattsText.text(-5), "0 W")
    }
}
