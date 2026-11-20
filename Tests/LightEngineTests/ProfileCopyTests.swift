import XCTest
@testable import LightEngine

final class ProfileCopyTests: XCTestCase {
    func testReadOnlyProfilesRefuseEdits() {
        let builtin = FixtureTemplates.named("dimmer")!
        XCTAssertTrue(ProfileCopy.isReadOnly(builtin))
        var types = [builtin]
        var edited = builtin
        edited.modes[0].channels[0].invert = true
        XCTAssertThrowsError(try ProfileCopy.update(edited, in: &types)) { error in
            XCTAssertEqual(String(describing: error), ProfileCopy.editPrompt)
        }
        XCTAssertEqual(types, [builtin])
        XCTAssertFalse(builtin.modes[0].channels[0].invert)
    }

    func testDuplicateKeepsTheOriginalAndLinksTheCopy() throws {
        let source = richProfile(origin: .imported)
        let before = source
        var types = [source]
        let copy = ProfileCopy.addCopy(source, name: "House bar", to: &types)
        XCTAssertEqual(types[0], before)
        XCTAssertEqual(types.count, 2)
        XCTAssertEqual(copy.name, "House bar")
        XCTAssertNotEqual(copy.id, source.id)
        XCTAssertEqual(copy.origin, .custom)
        XCTAssertEqual(copy.sourceID, source.id)
        XCTAssertEqual(copy.sourceName, source.name)
        XCTAssertEqual(copy.modes.count, source.modes.count)
        XCTAssertEqual(copy.modes[0].channels.map(\.attribute), source.modes[0].channels.map(\.attribute))
        XCTAssertEqual(copy.modes[0].channels[1].capabilities, source.modes[0].channels[1].capabilities)
        XCTAssertEqual(copy.modes[0].beams, source.modes[0].beams)
        XCTAssertEqual(copy.wheels, source.wheels)
        XCTAssertEqual(copy.physical, source.physical)
        XCTAssertFalse(ProfileCopy.isReadOnly(copy))

        var customized = copy
        customized.modes[0].channels[0].defaultValue = 0.25
        try ProfileCopy.update(customized, in: &types)
        XCTAssertEqual(types[0], before)
        XCTAssertEqual(types[1].modes[0].channels[0].defaultValue, 0.25)

        let data = try JSONEncoder().encode(customized)
        let again = try JSONDecoder().decode(FixtureType.self, from: data)
        XCTAssertEqual(again.sourceID, source.id)
        XCTAssertEqual(again.sourceName, source.name)
        XCTAssertEqual(again.origin, .custom)
        XCTAssertEqual(again.modes[0].beams?.cells.count, 7)
    }

    func testRepointOffersOnlyTheFixturesOnThatProfile() {
        let source = FixtureTemplates.named("generic-led-bar")!
        var types = [source]
        let copy = ProfileCopy.addCopy(source, name: "", to: &types)
        XCTAssertEqual(copy.name, "\(source.name) (Custom)")
        var fixtures = [
            Fixture(id: "bar-1", typeID: source.id, modeID: "7cell", universe: 1, address: 1),
            Fixture(id: "bar-2", typeID: source.id, modeID: "7cell", universe: 1, address: 30),
            Fixture(id: "par", typeID: "par-rgb", modeID: "standard", universe: 1, address: 60),
        ]
        let moved = ProfileCopy.repoint(&fixtures, from: source.id, to: copy.id)
        XCTAssertEqual(moved, ["bar-1", "bar-2"])
        XCTAssertEqual(fixtures.map(\.typeID), [copy.id, copy.id, "par-rgb"])
        XCTAssertEqual(types[0].id, source.id)
        XCTAssertEqual(types[0].modes[0].beams?.cells.count, 7)
    }

    func testReimportLeavesTheOriginalIntact() {
        var types: [FixtureType] = []
        let first = ProfileCopy.importType(richProfile(origin: .custom), into: &types)
        XCTAssertEqual(first.origin, .imported)
        XCTAssertNil(first.sourceID)
        var second = first
        second.modes[0].channels[0].defaultValue = 1
        second.name = "Replacement"
        let kept = ProfileCopy.importType(second, into: &types)
        XCTAssertEqual(types.count, 1)
        XCTAssertEqual(kept, first)
        XCTAssertEqual(types[0].name, first.name)
        XCTAssertEqual(types[0].modes[0].channels[0].defaultValue, 0)
    }

    private func richProfile(origin: ProfileOrigin) -> FixtureType {
        let layout = BeamLayout.grid(columns: 7, rows: 1)
        return FixtureType(
            id: "bar",
            name: "Seven cell",
            manufacturer: "Generic",
            modes: [
                FixtureMode(id: "7cell", name: "7 cell", channels: [
                    ChannelDef(attribute: "dimmer", kind: .intensity, sourceName: "Dimmer"),
                    ChannelDef(attribute: "gobo", kind: .gobo, fadeable: false, sourceName: "Gobo", capabilities: [
                        CapabilityRange(name: "Open", dmxFrom: 0, dmxTo: 15, kind: "open"),
                        CapabilityRange(name: "Dots", dmxFrom: 16, dmxTo: 31, kind: "gobo", goboID: "dots-3"),
                    ]),
                ], beams: layout),
            ],
            model: "Seven cell",
            wheels: [FixtureWheel(name: "Gobo", slots: [WheelSlot(name: "Open"), WheelSlot(name: "Dots")])],
            physical: PhysicalData(widthMM: 700, heightMM: 200, depthMM: 150),
            origin: origin
        )
    }
}
