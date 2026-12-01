import XCTest
@testable import LightEngine

final class DeltaTextTests: XCTestCase {
    func testText() {
        XCTAssertEqual(DeltaText.text(from: 0.5, to: 0.55), "+5%")
        XCTAssertEqual(DeltaText.text(from: 1, to: 0.25), "-75%")
        XCTAssertEqual(DeltaText.text(from: 0.3, to: 0.304), "±0%")
        XCTAssertEqual(DeltaText.text(from: 0, to: 1), "+100%")
        XCTAssertEqual(DeltaText.text(from: 0.2, to: 0.2), "±0%")
    }
}
