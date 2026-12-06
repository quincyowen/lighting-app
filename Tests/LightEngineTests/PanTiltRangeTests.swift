import XCTest
@testable import LightEngine

final class PanTiltRangeTests: XCTestCase {
func testScale() {
        XCTAssertEqual(PanTiltRange.scale(0.5, low: 0.25, high: 0.75, invert: false), 0.5, accuracy: 1e-9)
        XCTAssertEqual(PanTiltRange.scale(0, low: 0.25, high: 0.75, invert: true), 0.75, accuracy: 1e-9)
        XCTAssertEqual(PanTiltRange.scale(1, low: 0.25, high: 0.75, invert: false), 0.75, accuracy: 1e-9)
        XCTAssertEqual(PanTiltRange.scale(2, low: -1, high: 0.5, invert: false), 0.5, accuracy: 1e-9)
    }

    func testUnscaleRoundTrip() {
        XCTAssertEqual(PanTiltRange.unscale(0.5, low: 0.25, high: 0.75, invert: false), 0.5, accuracy: 1e-9)
        XCTAssertEqual(PanTiltRange.unscale(0.75, low: 0.25, high: 0.75, invert: true), 0, accuracy: 1e-9)
        XCTAssertEqual(PanTiltRange.unscale(0.9, low: 0.25, high: 0.75, invert: false), 1, accuracy: 1e-9)
        XCTAssertEqual(PanTiltRange.unscale(0.4, low: 0.5, high: 0.5, invert: false), 0)
        let s = PanTiltRange.scale(0.3, low: 0.1, high: 0.9, invert: true)
        XCTAssertEqual(PanTiltRange.unscale(s, low: 0.1, high: 0.9, invert: true), 0.3, accuracy: 1e-9)
    }
}
