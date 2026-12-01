import XCTest
@testable import LightEngine

final class RDMStatusTextTests: XCTestCase {
    func testText() {
        XCTAssertEqual(RDMStatusText.text(type: 0), "None")
        XCTAssertEqual(RDMStatusText.text(type: 1), "Get last message")
        XCTAssertEqual(RDMStatusText.text(type: 3), "Warning")
        XCTAssertEqual(RDMStatusText.text(type: 4), "Error")
        XCTAssertEqual(RDMStatusText.text(type: 0x12), "Advisory (cleared)")
        XCTAssertEqual(RDMStatusText.text(type: 0x14), "Error (cleared)")
        XCTAssertEqual(RDMStatusText.text(type: 5), "Unknown")
        XCTAssertEqual(RDMStatusText.text(type: -1), "Unknown")
    }
}
