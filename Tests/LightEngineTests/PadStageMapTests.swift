import XCTest
@testable import LightEngine

final class PadStageMapTests: XCTestCase {
    func testPositionsUsePlotAndSpreadUnplaced() {
        let fixtures = [
            Fixture(id: "a", typeID: "gen", modeID: "std", universe: 1, address: 1, stageX: 0.9, stageY: 0.1),
            Fixture(id: "b", typeID: "gen", modeID: "std", universe: 1, address: 10),
            Fixture(id: "c", typeID: "gen", modeID: "std", universe: 1, address: 20),
        ]
        XCTAssertEqual(PadStageMap.positions(fixtures), ["a": [0.9, 0.1], "b": [0.25, 0.5], "c": [0.75, 0.5]])
        let layer = PadStageMap.layer(fixtures: fixtures, cols: 2, rows: 2, levels: [0, 1, 0, 0], colors: [])
        XCTAssertEqual(layer.fixtureIDs, ["", "a", "b", "c"])
        XCTAssertTrue(layer.enabled)
    }

    func testEngineDrivesFixturesFromPad() throws {
        let engine = try testEngine(cues: [], playbacks: [])
        // Unplaced test fixtures fw, sp, mh spread to x = 1/6, 1/2, 5/6 -> cells 0, 1, 2 of a 3 x 1 pad.
        engine.setPadOutput(levels: [1, 0, 0.5], colors: [PadRGB(1, 0, 0), PadRGB(0, 1, 0), PadRGB(0, 0, 1)], cols: 3, rows: 1)
        near(engine.value(fixture: "fw", attribute: "dimmer"), 1)
        near(engine.value(fixture: "fw", attribute: "red"), 1)
        near(engine.value(fixture: "mh", attribute: "dimmer"), 0.5)
        near(engine.value(fixture: "mh", attribute: "blue"), 1)
        near(engine.value(fixture: "sp", attribute: "dimmer"), 0)
        engine.setPadOutput(levels: [], colors: [], cols: 3, rows: 1, enabled: false)
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0)
    }
}
