import XCTest
@testable import LightEngine

final class CueNumberTextTests: XCTestCase {
    func testText() {
        XCTAssertEqual(CueNumberText.text(1), "1")
        XCTAssertEqual(CueNumberText.text(1.5), "1.5")
        XCTAssertEqual(CueNumberText.text(1.25), "1.25")
        XCTAssertEqual(CueNumberText.text(0.125), "0.125")
        XCTAssertEqual(CueNumberText.text(10.1), "10.1")
        XCTAssertEqual(CueNumberText.text(2.0004), "2")
        XCTAssertEqual(CueNumberText.text(100), "100")
        XCTAssertEqual(CueNumberText.text(-0.0001), "0")
    }
}
