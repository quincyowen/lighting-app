import XCTest
@testable import LightEngine

final class PadColorMixTests: XCTestCase {
    func key(_ fixture: String, _ attribute: String) -> FixtureAttribute {
        FixtureAttribute(fixture: fixture, attribute: attribute)
    }

    func testBlendMixesByThePostMasterLevel() {
        var levels = [
            key("fw", "dimmer"): 0.2,
            key("fw", "red"): 1.0,
            key("fw", "green"): 0.0,
            key("fw", "blue"): 0.0,
        ]
        var layer = PadOutputLayer(fixtureIDs: ["fw"])
        layer.enabled = true
        layer.writesColor = true
        layer.colorMix = .blend
        layer.intensities = [1]
        layer.master = 0.5
        layer.colors = [PadRGB(0, 0, 1)]
        layer.apply(to: &levels)
        XCTAssertEqual(levels[key("fw", "dimmer")], 0.5)
        XCTAssertEqual(levels[key("fw", "red")], 0.5)
        XCTAssertEqual(levels[key("fw", "green")], 0)
        XCTAssertEqual(levels[key("fw", "blue")], 0.5)
    }

    func testBlendLeavesColorAloneWhenThePadIsDark() {
        var levels = [key("fw", "red"): 0.8]
        var layer = PadOutputLayer(fixtureIDs: ["fw"])
        layer.enabled = true
        layer.writesColor = true
        layer.colorMix = .blend
        layer.intensities = [0]
        layer.colors = [PadRGB(0, 1, 0)]
        layer.apply(to: &levels)
        XCTAssertEqual(levels[key("fw", "red")], 0.8)
        XCTAssertNil(levels[key("fw", "green")])
    }

    func testReplaceStillOverwrites() {
        var levels = [key("fw", "red"): 0.25]
        var layer = PadOutputLayer(fixtureIDs: ["fw"])
        layer.enabled = true
        layer.writesColor = true
        layer.intensities = [0.4]
        layer.colors = [PadRGB(1, 0, 0)]
        layer.apply(to: &levels)
        XCTAssertEqual(layer.colorMix, .replace)
        XCTAssertEqual(levels[key("fw", "red")], 1)
        XCTAssertEqual(levels[key("fw", "green")], 0)
        XCTAssertEqual(levels[key("fw", "blue")], 0)
    }
}
