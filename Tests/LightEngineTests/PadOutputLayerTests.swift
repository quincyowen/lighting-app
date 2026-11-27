import XCTest
@testable import LightEngine

final class PadOutputLayerTests: XCTestCase {
    func k(_ f: String, _ a: String) -> FixtureAttribute { FixtureAttribute(fixture: f, attribute: a) }

    func testDisabledChangesNothing() {
        var levels = [k("fw", "dimmer"): 0.2]
        var layer = PadOutputLayer(fixtureIDs: ["fw"])
        layer.intensities = [1]
        layer.apply(to: &levels)
        XCTAssertEqual(levels, [k("fw", "dimmer"): 0.2])
    }

    func testHTP() {
        var levels = [k("fw", "dimmer"): 0.2, k("sp", "dimmer"): 0.8]
        var layer = PadOutputLayer(fixtureIDs: ["fw", "", "sp", "mh"])
        layer.enabled = true
        layer.intensities = [1, 1, 0.5, 0.6]
        layer.master = 0.5
        layer.apply(to: &levels)
        XCTAssertEqual(levels, [k("fw", "dimmer"): 0.5, k("sp", "dimmer"): 0.8, k("mh", "dimmer"): 0.3])
    }

    func testLTP() {
        var levels = [k("fw", "dimmer"): 0.2, k("sp", "dimmer"): 0.8]
        var layer = PadOutputLayer(fixtureIDs: ["fw", "sp"])
        layer.enabled = true
        layer.mode = .ltp
        layer.intensities = [1, 0.5]
        layer.master = 0.5
        layer.apply(to: &levels)
        XCTAssertEqual(levels, [k("fw", "dimmer"): 0.5, k("sp", "dimmer"): 0.25])
    }

    func testColorsAndShortIntensities() {
        var levels = [k("sp", "dimmer"): 0.8]
        var layer = PadOutputLayer(fixtureIDs: ["fw", "sp", "mh"])
        layer.enabled = true
        layer.writesColor = true
        layer.intensities = [1, 0]
        layer.colors = [PadRGB(1, 0, 0), PadRGB(0, 1, 0), PadRGB(0, 0, 1)]
        layer.apply(to: &levels)
        XCTAssertEqual(levels[k("fw", "dimmer")], 1)
        XCTAssertEqual(levels[k("fw", "red")], 1)
        XCTAssertEqual(levels[k("fw", "green")], 0)
        XCTAssertEqual(levels[k("fw", "blue")], 0)
        XCTAssertEqual(levels[k("sp", "dimmer")], 0.8)
        XCTAssertNil(levels[k("sp", "red")])
        XCTAssertEqual(levels[k("mh", "dimmer")], 0)
        XCTAssertNil(levels[k("mh", "blue")])
    }
}
