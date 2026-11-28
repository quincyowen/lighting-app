import XCTest
@testable import LightEngine

final class ColorNamesTests: XCTestCase {
    func testNearest() {
        XCTAssertEqual(ColorNames.nearest(hex: "#FF0000"), "Red")
        XCTAssertEqual(ColorNames.nearest(hex: "fe7f01"), "Orange")
        XCTAssertEqual(ColorNames.nearest(hex: "102030"), "Black")
        XCTAssertEqual(ColorNames.nearest(hex: "ffe0b0"), "Warm White")
        XCTAssertEqual(ColorNames.table.count, 12)
        XCTAssertNil(ColorNames.nearest(hex: "zzzzzz"))
        XCTAssertNil(ColorNames.nearest(hex: "fff"))
    }
}
