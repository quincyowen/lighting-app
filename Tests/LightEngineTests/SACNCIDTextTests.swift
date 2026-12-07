import XCTest
@testable import LightEngine

final class SACNCIDTextTests: XCTestCase {
    func testFormat() {
        let b = Array(0..<16)
        XCTAssertEqual(SACNCIDText.text(b), "00010203-0405-0607-0809-0a0b0c0d0e0f")
        XCTAssertEqual(SACNCIDText.text(Array(repeating: 255, count: 16)), "ffffffff-ffff-ffff-ffff-ffffffffffff")
    }

    func testRejects() {
        XCTAssertNil(SACNCIDText.text(Array(0..<15)))
        XCTAssertNil(SACNCIDText.text(Array(repeating: 256, count: 16)))
        XCTAssertNil(SACNCIDText.text([]))
    }
}
