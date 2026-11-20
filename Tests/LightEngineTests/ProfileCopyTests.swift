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

    func testUpdateKeepsAddressMatchesModeByNameAndUndoes() {
        let source = FixtureType(id: "src", name: "Original", modes: [
            FixtureMode(id: "old", name: "Wide", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
        ], origin: .imported)
        let copy = FixtureType(id: "copy", name: "Original (Custom)", modes: [
            FixtureMode(id: "renamed", name: "Wide", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
        ], origin: .custom, sourceID: source.id, sourceName: source.name)
        var fixtures = [
            Fixture(id: "a", name: "Front", typeID: source.id, modeID: "old", universe: 2, address: 11),
            Fixture(id: "b", name: "Other", typeID: "par", modeID: "standard", universe: 1, address: 1),
        ]
        let plan = ProfileCopy.plan(fixtures: fixtures, types: [source, copy], copy: copy)
        XCTAssertEqual(ProfileCopy.updateQuestion(count: 1, original: "Original", edited: "Original (Custom)"), "Update the 1 fixture using Original to use Original (Custom)?")
        XCTAssertTrue(plan.flags.isEmpty)
        XCTAssertEqual(plan.assignments.map(\.modeID), ["renamed"])
        let before = fixtures
        ProfileCopy.apply(plan, to: &fixtures)
        XCTAssertEqual(fixtures[0].typeID, "copy")
        XCTAssertEqual(fixtures[0].modeID, "renamed")
        XCTAssertEqual(fixtures[0].universe, 2)
        XCTAssertEqual(fixtures[0].address, 11)
        XCTAssertEqual(fixtures[1], before[1])
        ProfileCopy.undo(plan, on: &fixtures)
        XCTAssertEqual(fixtures, before)
    }

    func testChannelGrowthIsFlaggedBeforeThePatchChanges() {
        let source = FixtureType(id: "src", name: "Bar", modes: [
            FixtureMode(id: "m", name: "Cells", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
        ], origin: .imported)
        let copy = FixtureType(id: "copy", name: "Bar (Custom)", modes: [
            FixtureMode(id: "m2", name: "Cells", channels: [
                ChannelDef(attribute: "dimmer", kind: .intensity),
                ChannelDef(attribute: "red", kind: .color),
                ChannelDef(attribute: "green", kind: .color),
                ChannelDef(attribute: "blue", kind: .color),
            ]),
        ], origin: .custom, sourceID: source.id, sourceName: source.name)
        let neighbor = FixtureType(id: "par", name: "Par", modes: [
            FixtureMode(id: "standard", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
        ])
        let fixtures = [
            Fixture(id: "bar", name: "Bar 1", typeID: source.id, modeID: "m", universe: 1, address: 1),
            Fixture(id: "room", name: "Room", typeID: "src", modeID: "m", universe: 1, address: 40),
            Fixture(id: "par", name: "Special", typeID: "par", modeID: "standard", universe: 1, address: 3),
        ]
        let plan = ProfileCopy.plan(fixtures: fixtures, types: [source, copy, neighbor], copy: copy)
        XCTAssertEqual(plan.flags.map(\.fixtureID), ["bar"])
        XCTAssertEqual(plan.flags[0].fromChannels, 1)
        XCTAssertEqual(plan.flags[0].toChannels, 4)
        XCTAssertTrue(plan.flags[0].detail.contains("Special"))
        XCTAssertEqual(fixtures[0].typeID, source.id)
        XCTAssertFalse(plan.flags.contains { $0.fixtureID == "room" })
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
