import XCTest
@testable import LightEngine

final class FinePairsTests: XCTestCase {
    func testCanonical() {
        XCTAssertEqual(FinePairs.canonical("  Pan_Fine "), "pan fine")
        XCTAssertEqual(FinePairs.canonical("Color--Wheel   1"), "color wheel 1")
        XCTAssertEqual(FinePairs.canonical(""), "")
    }

    func testPairs() {
        let names = ["Pan", "Pan Fine", "Tilt", "tilt_fine", "Dimmer", "Zoom-Fine", "fine", "Color Wheel", "COLOR WHEEL FINE"]
        XCTAssertEqual(FinePairs.pairs(names), [1: 0, 3: 2, 8: 7])
        XCTAssertEqual(FinePairs.pairs(["Dimmer fine", "dimmer", "Dimmer"]), [0: 1])
        XCTAssertEqual(FinePairs.pairs([]), [:])
    }
}
