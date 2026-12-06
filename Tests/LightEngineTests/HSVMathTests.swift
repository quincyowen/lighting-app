import XCTest
@testable import LightEngine

final class HSVMathTests: XCTestCase {
func testPrimaries() {
        let red = HSVMath.toHSV(r: 1, g: 0, b: 0)
        XCTAssertEqual(red.h, 0, accuracy: 1e-9); XCTAssertEqual(red.s, 1, accuracy: 1e-9); XCTAssertEqual(red.v, 1, accuracy: 1e-9)
        XCTAssertEqual(HSVMath.toHSV(r: 0, g: 1, b: 0).h, 120, accuracy: 1e-9)
        XCTAssertEqual(HSVMath.toHSV(r: 0, g: 0, b: 1).h, 240, accuracy: 1e-9)
        XCTAssertEqual(HSVMath.toHSV(r: 1, g: 0, b: 0.5).h, 330, accuracy: 1e-9)
        let gray = HSVMath.toHSV(r: 0.5, g: 0.5, b: 0.5)
        XCTAssertEqual(gray.h, 0); XCTAssertEqual(gray.s, 0); XCTAssertEqual(gray.v, 0.5, accuracy: 1e-9)
    }

    func testBackAndWrap() {
        let c = HSVMath.toRGB(h: 120, s: 1, v: 1)
        XCTAssertEqual(c.r, 0, accuracy: 1e-9); XCTAssertEqual(c.g, 1, accuracy: 1e-9); XCTAssertEqual(c.b, 0, accuracy: 1e-9)
        let w = HSVMath.toRGB(h: -120, s: 1, v: 1)
        XCTAssertEqual(w.b, 1, accuracy: 1e-9); XCTAssertEqual(w.r, 0, accuracy: 1e-9)
        let hsv = HSVMath.toHSV(r: 0.2, g: 0.4, b: 0.6)
        let rgb = HSVMath.toRGB(h: hsv.h, s: hsv.s, v: hsv.v)
        XCTAssertEqual(rgb.r, 0.2, accuracy: 1e-9); XCTAssertEqual(rgb.g, 0.4, accuracy: 1e-9); XCTAssertEqual(rgb.b, 0.6, accuracy: 1e-9)
    }
}
