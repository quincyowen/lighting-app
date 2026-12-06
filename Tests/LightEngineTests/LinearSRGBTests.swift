import XCTest
@testable import LightEngine

final class LinearSRGBTests: XCTestCase {
func testEncode() {
        XCTAssertEqual(LinearSRGB.encode(0), 0, accuracy: 1e-12)
        XCTAssertEqual(LinearSRGB.encode(1), 1, accuracy: 1e-9)
        XCTAssertEqual(LinearSRGB.encode(0.5), 0.7353569830524495, accuracy: 1e-6)
        XCTAssertEqual(LinearSRGB.encode(0.002), 0.02584, accuracy: 1e-9)
    }

    func testDecodeRoundTripAndClamp() {
        XCTAssertEqual(LinearSRGB.decode(0.5), 0.21404114048223255, accuracy: 1e-6)
        XCTAssertEqual(LinearSRGB.decode(LinearSRGB.encode(0.3)), 0.3, accuracy: 1e-9)
        XCTAssertEqual(LinearSRGB.encode(5), 1, accuracy: 1e-9)
        XCTAssertEqual(LinearSRGB.decode(-1), 0, accuracy: 1e-12)
    }
}
