import XCTest
@testable import LightEngine

final class AngleTextTests: XCTestCase {
    func testText() {
        XCTAssertEqual(AngleText.text(45), "+45.0°")
        XCTAssertEqual(AngleText.text(-90), "-90.0°")
        XCTAssertEqual(AngleText.text(270), "-90.0°")
        XCTAssertEqual(AngleText.text(180), "-180.0°")
        XCTAssertEqual(AngleText.text(0), "0.0°")
        XCTAssertEqual(AngleText.text(-0.04), "0.0°")
        XCTAssertEqual(AngleText.text(12.34), "+12.3°")
    }
}
