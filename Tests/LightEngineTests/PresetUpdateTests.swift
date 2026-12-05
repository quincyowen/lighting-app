import XCTest
@testable import LightEngine

final class PresetUpdateTests: XCTestCase {
    private let preset = Preset(id: "blue", name: "Blue", groupValues: ["washes": ["blue": CueCell(value: 1)]],
                                fixtureValues: ["w1": ["blue": CueCell(value: 1), "red": CueCell(value: 0)]])
    private let programmer: [String: [String: Double]] = ["w1": ["red": 0.5, "green": 0.25], "w2": ["blue": 2]]

    func testStoreReplaces() {
        let p = PresetUpdate.apply(preset, programmer: programmer, mode: .store)
        XCTAssertEqual(p.groupValues.count, 0)
        XCTAssertEqual(p.fixtureValues["w1"]?["red"]?.value, 0.5)
        XCTAssertEqual(p.fixtureValues["w1"]?["green"]?.value, 0.25)
        XCTAssertNil(p.fixtureValues["w1"]?["blue"])
        XCTAssertEqual(p.fixtureValues["w2"]?["blue"]?.value, 1)
        XCTAssertEqual(p.name, "Blue")
    }

    func testUpdateOverwritesAndKeeps() {
        let p = PresetUpdate.apply(preset, programmer: programmer, mode: .update)
        XCTAssertEqual(p.fixtureValues["w1"]?["red"]?.value, 0.5)
        XCTAssertEqual(p.fixtureValues["w1"]?["blue"]?.value, 1)
        XCTAssertEqual(p.fixtureValues["w1"]?["green"]?.value, 0.25)
        XCTAssertEqual(p.groupValues["washes"]?["blue"]?.value, 1)
    }

    func testMergeOnlyAdds() {
        let p = PresetUpdate.apply(preset, programmer: programmer, mode: .merge)
        XCTAssertEqual(p.fixtureValues["w1"]?["red"]?.value, 0)
        XCTAssertEqual(p.fixtureValues["w1"]?["green"]?.value, 0.25)
        XCTAssertEqual(p.fixtureValues["w2"]?["blue"]?.value, 1)
    }

    func testUpdateShowAndErrors() throws {
        var show = MCPRig.show()
        show.presets = [preset]
        let updated = try PresetUpdate.update(show: show, presetID: "blue", programmer: ["w2": ["red": 1]], mode: .update)
        XCTAssertEqual(updated.presets[0].fixtureValues["w2"]?["red"]?.value, 1)
        XCTAssertEqual(updated.presets[0].fixtureValues["w1"]?["blue"]?.value, 1)
        XCTAssertThrowsError(try PresetUpdate.update(show: show, presetID: "nope", programmer: ["w1": ["red": 1]], mode: .update))
        XCTAssertThrowsError(try PresetUpdate.update(show: show, presetID: "blue", programmer: ["w1": [:]], mode: .merge))
        let e = try Engine(show: updated)
        try e.recallPreset("blue")
        XCTAssertEqual(MCPRig.level(e, "w2", "red"), 1)
    }
}
