import XCTest
@testable import LightEngine

final class HueWheelPointTests: XCTestCase {
    private func hsClose(_ v: WheelHS?, _ h: Double, _ s: Double, file: StaticString = #filePath, line: UInt = #line) {
        guard let v else { return XCTFail("nil", file: file, line: line) }
        XCTAssertEqual(v.hue, h, accuracy: 1e-9, file: file, line: line)
        XCTAssertEqual(v.saturation, s, accuracy: 1e-9, file: file, line: line)
    }

    func testHS() {
        hsClose(HueWheelPoint.hs(x: 10, y: 0, radius: 10), 0, 1)
        hsClose(HueWheelPoint.hs(x: 0, y: 5, radius: 10), 90, 0.5)
        hsClose(HueWheelPoint.hs(x: -3, y: 0, radius: 10), 180, 0.3)
        hsClose(HueWheelPoint.hs(x: 0, y: -20, radius: 10), 270, 1)
        hsClose(HueWheelPoint.hs(x: 0, y: 0, radius: 10), 0, 0)
        XCTAssertNil(HueWheelPoint.hs(x: 1, y: 1, radius: 0))
    }

    func testPoint() {
        let a = HueWheelPoint.point(hue: 90, saturation: 1, radius: 10)
        XCTAssertEqual(a[0], 0, accuracy: 1e-9); XCTAssertEqual(a[1], 10, accuracy: 1e-9)
        let b = HueWheelPoint.point(hue: -90, saturation: 2, radius: 1)
        XCTAssertEqual(b[0], 0, accuracy: 1e-9); XCTAssertEqual(b[1], -1, accuracy: 1e-9)
        let c = HueWheelPoint.point(hue: 405, saturation: 0.5, radius: 2)
        XCTAssertEqual(c[0], cos(Double.pi / 4), accuracy: 1e-9); XCTAssertEqual(c[1], sin(Double.pi / 4), accuracy: 1e-9)
    }
}
