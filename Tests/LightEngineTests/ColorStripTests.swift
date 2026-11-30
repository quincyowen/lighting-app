import XCTest
@testable import LightEngine

final class ColorStripTests: XCTestCase {
    func testStepped() {
        XCTAssertEqual(ColorStrip.stepped(["r", "g", "b"], count: 6), ["r", "r", "g", "g", "b", "b"])
        XCTAssertEqual(ColorStrip.stepped(["r", "g", "b", "w"], count: 2), ["r", "b"])
        XCTAssertEqual(ColorStrip.stepped(["r"], count: 3), ["r", "r", "r"])
        XCTAssertEqual(ColorStrip.stepped([], count: 3), [])
        XCTAssertEqual(ColorStrip.stepped(["r"], count: 0), [])
    }

    func testBlended() {
        XCTAssertEqual(ColorStrip.blended(["#FF0000", "0000ff"], count: 3), ["#FF0000", "#800080", "#0000FF"])
        XCTAssertEqual(ColorStrip.blended(["#000000", "#FFFFFF", "#000000"], count: 5), ["#000000", "#808080", "#FFFFFF", "#808080", "#000000"])
        XCTAssertEqual(ColorStrip.blended(["#00FF00", "#FF0000"], count: 1), ["#00FF00"])
        XCTAssertEqual(ColorStrip.blended(["oops", "#FFFFFF"], count: 2), ["#000000", "#FFFFFF"])
    }
}
