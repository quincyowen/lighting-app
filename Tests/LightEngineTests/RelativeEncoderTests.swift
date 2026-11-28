import XCTest
@testable import LightEngine

final class RelativeEncoderTests: XCTestCase {
    func testTwos() {
        XCTAssertEqual(RelativeEncoder.delta(value: 1, mode: "twos"), 1)
        XCTAssertEqual(RelativeEncoder.delta(value: 127, mode: "twos"), -1)
        XCTAssertEqual(RelativeEncoder.delta(value: 65, mode: "twos"), -63)
        XCTAssertEqual(RelativeEncoder.delta(value: 64, mode: "twos"), 0)
    }

    func testOtherModes() {
        XCTAssertEqual(RelativeEncoder.delta(value: 65, mode: "offset"), 1)
        XCTAssertEqual(RelativeEncoder.delta(value: 63, mode: "offset"), -1)
        XCTAssertEqual(RelativeEncoder.delta(value: 65, mode: "signbit"), -1)
        XCTAssertEqual(RelativeEncoder.delta(value: 1, mode: "signbit"), 1)
        XCTAssertEqual(RelativeEncoder.delta(value: 64, mode: "signbit"), 0)
        XCTAssertEqual(RelativeEncoder.delta(value: 5, mode: "x"), 0)
        XCTAssertEqual(RelativeEncoder.delta(value: 200, mode: "twos"), 0)
    }
}
