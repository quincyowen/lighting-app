import XCTest
@testable import LightEngine

final class DMXByteValueTests: XCTestCase {
    func testByte() {
        XCTAssertEqual(DMXByteValue.byte(0), 0)
        XCTAssertEqual(DMXByteValue.byte(1), 255)
        XCTAssertEqual(DMXByteValue.byte(0.5), 128)
        XCTAssertEqual(DMXByteValue.byte(0.1), 26)
    }

    func testClamp() {
        XCTAssertEqual(DMXByteValue.byte(3), 255)
        XCTAssertEqual(DMXByteValue.byte(-2), 0)
    }
}
