import XCTest
@testable import LightEngine

final class HueSortTests: XCTestCase {
    func testGreysThenHues() {
        let input = ["#0000FF", "zz", "#FF0080", "#FFFFFF", "#00ff00", "#808080", "#FF8000", "#000000", "#FFFF00", "#FF0000"]
        XCTAssertEqual(HueSort.sorted(input), ["#000000", "#808080", "#FFFFFF", "#FF0000", "#FF8000", "#FFFF00", "#00ff00", "#0000FF", "#FF0080", "zz"])
    }

    func testTiesByBrightness() {
        XCTAssertEqual(HueSort.sorted(["#800000", "FF0000", "#F2F2F0"]), ["#F2F2F0", "FF0000", "#800000"])
        XCTAssertEqual(HueSort.sorted([]), [])
        XCTAssertEqual(HueSort.sorted(["x", "y"]), ["x", "y"])
    }
}
