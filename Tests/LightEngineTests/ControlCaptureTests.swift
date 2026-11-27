import XCTest
@testable import LightEngine

final class ControlCaptureTests: XCTestCase {
    func testDetect() {
        XCTAssertEqual(ControlCapture.detect([127, 0, 127, 0]), .button)
        XCTAssertEqual(ControlCapture.detect([127]), .button)
        XCTAssertEqual(ControlCapture.detect([1, 1, 127, 65]), .wheel)
        XCTAssertEqual(ControlCapture.detect([0, 12, 40, 90, 127]), .fader)
        XCTAssertEqual(ControlCapture.detect([5, 9]), .unknown)
        XCTAssertEqual(ControlCapture.detect([64, 64, 64]), .unknown)
        XCTAssertEqual(ControlCapture.detect([]), .unknown)
    }
}
