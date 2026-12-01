import XCTest
@testable import LightEngine

final class RDMNackTextTests: XCTestCase {
    func testText() {
        XCTAssertEqual(RDMNackText.text(reason: 0), "Unknown PID")
        XCTAssertEqual(RDMNackText.text(reason: 4), "Write protected")
        XCTAssertEqual(RDMNackText.text(reason: 6), "Data out of range")
        XCTAssertEqual(RDMNackText.text(reason: 0x0A), "Proxy buffer full")
        XCTAssertEqual(RDMNackText.text(reason: 11), "NACK 0x000B")
        XCTAssertEqual(RDMNackText.text(reason: 0x8001), "NACK 0x8001")
        XCTAssertEqual(RDMNackText.text(reason: -1), "Invalid")
        XCTAssertEqual(RDMNackText.text(reason: 0x10000), "Invalid")
    }
}
