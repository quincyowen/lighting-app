import XCTest
@testable import LightEngine

final class SACNOptionsTextTests: XCTestCase {
    func testFlags() {
        XCTAssertEqual(SACNOptionsText.flags(0x80), ["preview"])
        XCTAssertEqual(SACNOptionsText.flags(0xE0), ["preview", "terminated", "forceSync"])
        XCTAssertEqual(SACNOptionsText.flags(0x40), ["terminated"])
    }

    func testNone() {
        XCTAssertEqual(SACNOptionsText.flags(0), [])
        XCTAssertEqual(SACNOptionsText.flags(0x1F), [])
    }
}
