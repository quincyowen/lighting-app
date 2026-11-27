import XCTest
@testable import LightEngine

final class PadRecordTests: XCTestCase {
    func testDimmersOnly() {
        var layer = PadOutputLayer(fixtureIDs: ["fw", "", "sp", "mh"])
        layer.intensities = [1, 1, 0.5, 0]
        layer.master = 0.5
        XCTAssertEqual(PadRecord.cueValues(layer), ["fw": ["dimmer": 0.5], "sp": ["dimmer": 0.25]])
    }

    func testWithColors() {
        var layer = PadOutputLayer(fixtureIDs: ["fw", "sp"])
        layer.intensities = [1]
        layer.writesColor = true
        layer.colors = [PadRGB(1, 0, 0.5), PadRGB(0, 1, 0)]
        XCTAssertEqual(PadRecord.cueValues(layer), ["fw": ["dimmer": 1, "red": 1, "green": 0, "blue": 0.5]])
    }

    func testEmpty() {
        XCTAssertEqual(PadRecord.cueValues(PadOutputLayer(fixtureIDs: [])), [:])
    }
}
