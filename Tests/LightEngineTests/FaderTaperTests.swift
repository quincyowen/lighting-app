import XCTest
@testable import LightEngine

final class FaderTaperTests: XCTestCase {
func testValueAndPosition() {
        XCTAssertEqual(FaderTaper.value(position: 0.5, exponent: 2), 0.25, accuracy: 1e-9)
        XCTAssertEqual(FaderTaper.position(value: 0.25, exponent: 2), 0.5, accuracy: 1e-9)
        XCTAssertEqual(FaderTaper.value(position: 0.5, exponent: 1), 0.5, accuracy: 1e-9)
    }

    func testClampAndRoundTrip() {
        XCTAssertEqual(FaderTaper.value(position: 2, exponent: 2), 1)
        XCTAssertEqual(FaderTaper.value(position: -1, exponent: 2), 0)
        XCTAssertEqual(FaderTaper.position(value: 3, exponent: 3), 1)
        let p = 0.37
        XCTAssertEqual(FaderTaper.position(value: FaderTaper.value(position: p, exponent: 2.5), exponent: 2.5), p, accuracy: 1e-9)
        XCTAssertEqual(FaderTaper.value(position: 0.5, exponent: 0), pow(0.5, 0.1), accuracy: 1e-9)
    }
}
