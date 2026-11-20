import XCTest
@testable import LightEngine

final class ProfileLayerTests: XCTestCase {
    func testEditsSitOnTopOfTheOriginal() {
        let base = FixtureTemplates.named("dimmer")!
        var edited = base
        edited.modes[0].channels[0].defaultValue = 0.4
        edited.modes[0].channels[0].invert = true
        edited.modes[0].channels[0].capabilities.append(CapabilityRange(name: "Full", dmxFrom: 250, dmxTo: 255, kind: "open"))
        let paths = ProfileLayer.changes(from: base, to: edited).map(\.path)
        XCTAssertTrue(paths.contains("mode/1ch/channel/dimmer/default"))
        XCTAssertTrue(paths.contains("mode/1ch/channel/dimmer/invert"))
        XCTAssertTrue(paths.contains { $0.hasSuffix("/capability/full@250") })
        XCTAssertEqual(base.modes[0].channels[0].invert, false)
        XCTAssertEqual(base.modes[0].channels[0].defaultValue, 0)

        let resetDefault = ProfileLayer.resetting(edited, to: base, path: "mode/1ch/channel/dimmer/default")
        XCTAssertEqual(resetDefault.modes[0].channels[0].defaultValue, 0)
        XCTAssertEqual(resetDefault.modes[0].channels[0].invert, true)
        XCTAssertEqual(resetDefault.modes[0].channels[0].capabilities.count, 1)

        let resetRange = ProfileLayer.resetting(edited, to: base, path: paths.first { $0.hasSuffix("/capability/full@250") }!)
        XCTAssertTrue(resetRange.modes[0].channels[0].capabilities.isEmpty)
        XCTAssertEqual(resetRange.modes[0].channels[0].invert, true)

        let restored = ProfileLayer.resettingAll(edited, to: base)
        XCTAssertEqual(restored.modes[0].channels[0].invert, false)
        XCTAssertEqual(restored.id, edited.id)
        XCTAssertEqual(FixtureTemplates.named("dimmer")?.modes[0].channels[0].invert, false)
    }

    func testLibraryUpdateMergesUnderOverridesAndFlagsConflicts() {
        let base = FixtureTemplates.named("dimmer")!
        var edited = base
        edited.modes[0].channels[0].defaultValue = 0.4
        edited.modes[0].channels[0].invert = true
        var incoming = base
        incoming.name = "Generic dimmer 2"
        incoming.modes[0].channels[0].highlight = 1
        incoming.modes[0].channels[0].defaultValue = 0.8
        incoming.modes[0].channels.append(ChannelDef(attribute: "fan", kind: .control, sourceName: "Fan"))
        let merged = ProfileLayer.merge(base: base, edited: edited, incoming: incoming)
        XCTAssertEqual(merged.edited.id, base.id)
        XCTAssertEqual(merged.edited.name, "Generic dimmer 2")
        XCTAssertEqual(merged.edited.modes[0].channels[0].highlight, 1)
        XCTAssertEqual(merged.edited.modes[0].channels[0].invert, true)
        XCTAssertEqual(merged.edited.modes[0].channels[0].defaultValue, 0.4)
        XCTAssertTrue(merged.edited.modes[0].channels.contains { $0.attribute == "fan" })
        XCTAssertEqual(merged.conflicts.map(\.path), ["mode/1ch/channel/dimmer/default"])
        XCTAssertEqual(base.modes[0].channels[0].defaultValue, 0)
    }

    func testRemovedUpstreamChannelKeepsTheUserEditAndReportsIt() {
        let base = FixtureTemplates.named("strobe")!
        var edited = base
        edited.modes[0].channels[1].capabilities[1].dmxTo = 200
        var incoming = base
        incoming.modes[0].channels.removeAll { $0.attribute == "shutter" }
        let merged = ProfileLayer.merge(base: base, edited: edited, incoming: incoming)
        let shutter = merged.edited.modes[0].channels.first { $0.attribute == "shutter" }
        XCTAssertEqual(shutter?.capabilities[1].dmxTo, 200)
        XCTAssertFalse(merged.conflicts.isEmpty)
    }

    func testReimportUpdatesPatchedFixturesInPlace() throws {
        let base = FixtureTemplates.named("dimmer")!
        var show = Show(
            name: "Room",
            fixtureTypes: [base],
            fixtures: [Fixture(id: "house", typeID: base.id, modeID: "1ch", universe: 1, address: 1)],
            cues: [],
            playbacks: []
        )
        var edited = base
        edited.modes[0].channels[0].invert = true
        edited.modes[0].channels[0].defaultValue = 0.4
        ProfileStore.write(base: base, edited: edited, conflicts: [], into: &show)
        XCTAssertEqual(show.fixtureTypes.count, 1)
        XCTAssertEqual(show.fixtureTypes[0].id, "dimmer")
        XCTAssertEqual(show.fixtures[0].typeID, "dimmer")
        XCTAssertEqual(show.profileBases[0].original.modes[0].channels[0].invert, false)
        let engine = try Engine(show: show)
        try engine.start()
        XCTAssertEqual(engine.dmx(universe: 1, address: 1), Int((0.6 * 255).rounded()))

        var incoming = base
        incoming.id = "dimmer-from-file"
        incoming.modes[0].channels[0].highlight = 1
        incoming.modes[0].channels[0].defaultValue = 0.2
        let adopted = ProfileStore.adopt(incoming: incoming, into: &show)
        XCTAssertTrue(adopted.updatedExisting)
        XCTAssertEqual(show.fixtureTypes.count, 1)
        XCTAssertEqual(show.fixtureTypes[0].id, "dimmer")
        XCTAssertEqual(show.fixtures[0].typeID, "dimmer")
        XCTAssertEqual(show.fixtureTypes[0].modes[0].channels[0].invert, true)
        XCTAssertEqual(show.fixtureTypes[0].modes[0].channels[0].defaultValue, 0.4)
        XCTAssertEqual(show.fixtureTypes[0].modes[0].channels[0].highlight, 1)
        XCTAssertEqual(adopted.conflicts.map(\.path), ["mode/1ch/channel/dimmer/default"])
        XCTAssertEqual(show.profileBases[0].original.modes[0].channels[0].highlight, 1)
        XCTAssertEqual(show.profileBases[0].original.modes[0].channels[0].defaultValue, 0.2)

        let data = try JSONEncoder().encode(show)
        let again = try JSONDecoder().decode(Show.self, from: data)
        XCTAssertEqual(again.profileBases[0].original.modes[0].channels[0].defaultValue, 0.2)
        XCTAssertEqual(again.fixtureTypes[0].modes[0].channels[0].invert, true)
    }
}
