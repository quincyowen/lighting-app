import XCTest
@testable import LightEngine

final class PinMaskTests: XCTestCase {
    func testSanitize() {
        XCTAssertEqual(PinMask.sanitize("12a3-45", maxLength: 4), "1234")
        XCTAssertEqual(PinMask.sanitize("٣12", maxLength: 4), "12")
        XCTAssertEqual(PinMask.sanitize("999", maxLength: -1), "")
    }

    func testMaskAndComplete() {
        XCTAssertEqual(PinMask.masked("123"), "•••")
        XCTAssertEqual(PinMask.masked(""), "")
        XCTAssertTrue(PinMask.isComplete("1234", length: 4))
        XCTAssertFalse(PinMask.isComplete("123", length: 4))
        XCTAssertFalse(PinMask.isComplete("12a4", length: 4))
        XCTAssertFalse(PinMask.isComplete("", length: 0))
    }
}
