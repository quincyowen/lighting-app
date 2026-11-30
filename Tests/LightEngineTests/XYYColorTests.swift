import XCTest
@testable import LightEngine

final class XYYColorTests: XCTestCase {
    func testPrimariesAndWhite() {
        XCTAssertEqual(XYYColor.hex(x: 0.3127, y: 0.3290, Y: 1), "#FFFFFF")
        XCTAssertEqual(XYYColor.hex(x: 0.64, y: 0.33, Y: 0.2126), "#FF0000")
        XCTAssertEqual(XYYColor.hex(x: 0.3, y: 0.6, Y: 0.7152), "#00FF00")
        XCTAssertEqual(XYYColor.hex(x: 0.15, y: 0.06, Y: 0.0722), "#0000FF")
    }

    func testGreyOutOfGamutAndZero() {
        XCTAssertEqual(XYYColor.hex(x: 0.3127, y: 0.3290, Y: 0.18), "#767676")
        XCTAssertEqual(XYYColor.hex(x: 0.7, y: 0.3, Y: 0.1), "#CC0000")
        XCTAssertEqual(XYYColor.hex(x: 0.2, y: 0, Y: 1), "#000000")
        XCTAssertEqual(XYYColor.hex(x: 0.2, y: 0.2, Y: 0), "#000000")
    }
}
