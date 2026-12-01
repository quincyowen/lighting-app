import XCTest
@testable import LightEngine

final class TemperatureTextTests: XCTestCase {
    func testText() {
        XCTAssertEqual(TemperatureText.text(celsius: 42), "42 °C (108 °F)")
        XCTAssertEqual(TemperatureText.text(celsius: -5), "-5 °C (23 °F)")
        XCTAssertEqual(TemperatureText.text(celsius: 36.6), "37 °C (98 °F)")
        XCTAssertEqual(TemperatureText.text(celsius: nil), "--")
    }

    func testStatus() {
        XCTAssertEqual(TemperatureText.status(celsius: 70, limit: 70), "hot")
        XCTAssertEqual(TemperatureText.status(celsius: 69.9, limit: 70), "ok")
        XCTAssertEqual(TemperatureText.status(celsius: nil, limit: 70), "unknown")
    }
}
