import XCTest
@testable import LightEngine

final class HueFadeTests: XCTestCase {
    func testShortWayRound() {
        XCTAssertEqual(HueFade.blend("#FF0000", "#0000FF", t: 0.5), "#FF00FF")
        XCTAssertEqual(HueFade.blend("#FF0000", "#00FF00", t: 0.5), "#FFFF00")
        XCTAssertEqual(HueFade.blend("FF0000", "#00FF00", t: 0), "#FF0000")
        XCTAssertEqual(HueFade.blend("#FF0000", "#00FF00", t: 7), "#00FF00")
    }

    func testGreysKeepTheOtherHue() {
        XCTAssertEqual(HueFade.blend("#FF0000", "#FFFFFF", t: 0.5), "#FF8080")
        XCTAssertEqual(HueFade.blend("#000000", "#0000FF", t: 0.5), "#404080")
        XCTAssertEqual(HueFade.blend("bad", "#00FF00", t: 1), "#00FF00")
    }
}
