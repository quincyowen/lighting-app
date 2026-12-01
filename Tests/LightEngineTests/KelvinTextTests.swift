import XCTest
@testable import LightEngine

final class KelvinTextTests: XCTestCase {
    func testText() {
        XCTAssertEqual(KelvinText.text(3200), "3200 K")
        XCTAssertEqual(KelvinText.text(5600.4), "5600 K")
        XCTAssertEqual(KelvinText.text(2699.5), "2700 K")
        XCTAssertEqual(KelvinText.text(0), "-- K")
    }

    func testWarmth() {
        XCTAssertEqual(KelvinText.warmth(3499.9), "warm")
        XCTAssertEqual(KelvinText.warmth(3500), "neutral")
        XCTAssertEqual(KelvinText.warmth(5000), "cool")
        XCTAssertEqual(KelvinText.warmth(-1), "unknown")
    }
}
