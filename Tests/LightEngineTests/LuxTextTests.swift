import XCTest
@testable import LightEngine

final class LuxTextTests: XCTestCase {
    func testLux() {
        XCTAssertEqual(LuxText.lux(footcandles: 50), 538.2, accuracy: 1e-9)
        XCTAssertEqual(LuxText.text(lux: 1076.4), "1076 lx (100.0 fc)")
        XCTAssertEqual(LuxText.text(lux: 500), "500 lx (46.5 fc)")
        XCTAssertEqual(LuxText.text(lux: 0.6), "1 lx (0.1 fc)")
        XCTAssertEqual(LuxText.text(lux: -3), "0 lx (0.0 fc)")
    }
}
