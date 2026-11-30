import XCTest
@testable import LightEngine

final class DMXInvertTests: XCTestCase {
    func testInvert() {
        XCTAssertEqual(DMXInvert.invert8(0), 255)
        XCTAssertEqual(DMXInvert.invert8(100), 155)
        XCTAssertEqual(DMXInvert.invert8(300), 0)
        XCTAssertEqual(DMXInvert.invert16(coarse: 0x12, fine: 0x34), [0xED, 0xCB])
        XCTAssertEqual(DMXInvert.invert16(coarse: 255, fine: 255), [0, 0])
        XCTAssertEqual(DMXInvert.invert16(coarse: -1, fine: 999), [255, 0])
    }

    func testApply() {
        XCTAssertEqual(DMXInvert.apply([0, 10, 200, 255], channels: [1, 3, 9, 0]), [255, 10, 55, 255])
        XCTAssertEqual(DMXInvert.apply([], channels: [1]), [])
    }
}
