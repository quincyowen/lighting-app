import LightEngine
import XCTest
@testable import Lighting

@MainActor
final class PresetProgrammerWriteTests: XCTestCase {
    private func session() throws -> (ShowSession, [String]) {
        let show = Show(name: "Presets", fixtureTypes: [], fixtures: [], cues: [], playbacks: [], pages: [Page(id: 1, name: "Main", playbackIDs: [])])
        let s = ShowSession(show: show, services: false, persist: false, locked: false, fileURL: nil, prime: false, exportDirectory: nil, startLive: false)
        s.newShow()
        let type = try XCTUnwrap(s.show.fixtureTypes.first { $0.id == "par-rgb" })
        s.addFixtures(typeID: "par-rgb", modeID: try XCTUnwrap(type.modes.first).id, name: "Par", count: 2, universe: 1, address: 1)
        let ids = s.show.fixtures.map(\.id)
        XCTAssertEqual(ids.count, 2)
        s.edit { $0.presets.append(Preset(id: "p", name: "P", fixtureValues: [ids[0]: ["red": CueCell(value: 0.2), "green": CueCell(value: 0.3)]])) }
        return (s, ids)
    }

    private func preset(_ s: ShowSession) throws -> Preset { try XCTUnwrap(s.show.presets.first { $0.id == "p" }) }

    func testUpdateOverwritesWhatTheProgrammerTouches() throws {
        let (s, ids) = try session()
        s.selectedFixtureIDs = Set(ids)
        s.setLevel(attribute: "red", value: 1)
        s.writeProgrammer(toPreset: "p", mode: .update)
        let p = try preset(s)
        XCTAssertEqual(p.fixtureValues[ids[0]]?["red"]?.value, 1)
        XCTAssertEqual(p.fixtureValues[ids[0]]?["green"]?.value, 0.3)
        XCTAssertEqual(p.fixtureValues[ids[1]]?["red"]?.value, 1)
        XCTAssertEqual(s.status, "Updated the preset from the programmer")
    }

    func testMergeOnlyAdds() throws {
        let (s, ids) = try session()
        s.selectedFixtureIDs = Set(ids)
        s.setLevel(attribute: "red", value: 1)
        s.writeProgrammer(toPreset: "p", mode: .merge)
        let p = try preset(s)
        XCTAssertEqual(p.fixtureValues[ids[0]]?["red"]?.value, 0.2)
        XCTAssertEqual(p.fixtureValues[ids[1]]?["red"]?.value, 1)
        XCTAssertEqual(s.status, "Merged the programmer into the preset")
    }

    func testEmptyProgrammerAndUnknownPreset() throws {
        let (s, ids) = try session()
        let before = try preset(s)
        s.writeProgrammer(toPreset: "p", mode: .update)
        XCTAssertEqual(try preset(s), before)
        XCTAssertEqual(s.status, "The programmer is empty")
        s.selectedFixtureIDs = [ids[0]]
        s.setLevel(attribute: "blue", value: 1)
        s.writeProgrammer(toPreset: "nope", mode: .update)
        XCTAssertEqual(s.status, "Unknown preset nope")
        XCTAssertEqual(try preset(s), before)
    }
}
