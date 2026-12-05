import XCTest
@testable import LightEngine

final class FixtureManagerTests: XCTestCase {
    func testAddLandsOnTheFirstFreeAddressAndNumbersTheFixtures() throws {
        var show = DemoShow.make()
        show = try FixtureManager.add(typeID: "dimmer", modeID: "1ch", name: "Spare", count: 2, universe: 1, to: show)
        let added = show.fixtures.filter { $0.name.hasPrefix("Spare") }
        XCTAssertEqual(added.map(\.name), ["Spare 1", "Spare 2"])
        XCTAssertEqual(added.map(\.address), [21, 22])
        XCTAssertEqual(added.map(\.universe), [1, 1])
        XCTAssertEqual(added.map(\.number), [10, 11])
        XCTAssertTrue(show.fixtures.allSatisfy { !$0.inStorage })
        XCTAssertEqual(FixtureManager.universes(in: show), [1])
        XCTAssertEqual(FixtureManager.tabTitle(universe: 1, used: PatchReport.usage(show)[1] ?? 0), "1 · \(PatchReport.usage(show)[1] ?? 0)/512")
    }

    func testAddSkipsAFullUniverse() throws {
        let wide = FixtureMode(id: "all", name: "All", channels: (0..<512).map { _ in
            ChannelDef(attribute: "dimmer", kind: .intensity)
        })
        let type = FixtureType(id: "wall", name: "Wall", modes: [wide])
        let blocker = Fixture(id: "wall", typeID: "wall", modeID: "all", universe: 1, address: 1)
        var show = Show(name: "Full", fixtureTypes: [type], fixtures: [blocker], cues: [], playbacks: [])
        show = try FixtureManager.add(typeID: "dimmer", modeID: "1ch", name: "Next", count: 1, universe: 1, to: show)
        let added = try XCTUnwrap(show.fixtures.first { $0.name == "Next" })
        XCTAssertEqual(added.universe, 2)
        XCTAssertEqual(added.address, 1)
        XCTAssertEqual(FixtureManager.universes(in: show), [1, 2])
    }

    func testGridHighlightsConflictsAndReaddressKeepsThePatch() throws {
        let type = FixtureType(id: "dimmer", name: "Dimmer", modes: [
            FixtureMode(id: "1ch", name: "1ch", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
        ])
        var a = Fixture(id: "a", name: "A", typeID: "dimmer", modeID: "1ch", universe: 1, address: 1, number: 1)
        var b = Fixture(id: "b", name: "B", typeID: "dimmer", modeID: "1ch", universe: 1, address: 5, number: 2)
        var show = Show(name: "Grid", fixtureTypes: [type], fixtures: [a, b], cues: [], playbacks: [])
        XCTAssertFalse(FixtureManager.cells(show, universe: 1)[0].conflict)
        show = try FixtureManager.readdress("b", universe: 1, address: 1, in: show)
        let cell = FixtureManager.cells(show, universe: 1)[0]
        XCTAssertEqual(cell.fixtureIDs, ["a", "b"])
        XCTAssertTrue(cell.conflict)
        XCTAssertEqual(show.fixtures.map(\.id), ["a", "b"])
        XCTAssertEqual(PatchMath.slots(for: show).map(\.address), [1, 1])

        a.sharedAddress = true
        b.sharedAddress = true
        b.address = 1
        show.fixtures = [a, b]
        XCTAssertFalse(FixtureManager.cells(show, universe: 1)[0].conflict)

        XCTAssertThrowsError(try FixtureManager.readdress("b", universe: 1, address: 512, in: {
            var wide = show
            wide.fixtureTypes[0].modes[0].channels = [
                ChannelDef(attribute: "dimmer", kind: .intensity),
                ChannelDef(attribute: "fan", kind: .control),
            ]
            return wide
        }()))
    }

    func testEditsNameNumberAndMode() throws {
        let type = FixtureType(id: "par", name: "Par", modes: [
            FixtureMode(id: "1ch", name: "Dimmer", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
            FixtureMode(id: "rgb", name: "RGB", channels: [
                ChannelDef(attribute: "red", kind: .color),
                ChannelDef(attribute: "green", kind: .color),
                ChannelDef(attribute: "blue", kind: .color),
            ]),
        ])
        let fixture = Fixture(id: "a", name: "Front", typeID: "par", modeID: "1ch", universe: 1, address: 10, number: 4)
        var show = Show(name: "Edit", fixtureTypes: [type], fixtures: [fixture], cues: [], playbacks: [])
        show = try FixtureManager.setName("a", name: "  Front L  ", in: show)
        XCTAssertEqual(show.fixtures[0].name, "Front L")
        XCTAssertThrowsError(try FixtureManager.setName("a", name: "   ", in: show))
        show = try FixtureManager.setNumber("a", number: 12, in: show)
        XCTAssertEqual(show.fixtures[0].number, 12)
        XCTAssertThrowsError(try FixtureManager.setNumber("a", number: 0, in: show))
        show.fixtures.append(Fixture(id: "b", typeID: "par", modeID: "1ch", universe: 1, address: 20, number: 8))
        XCTAssertThrowsError(try FixtureManager.setNumber("a", number: 8, in: show))
        show = try FixtureManager.setMode("a", modeID: "rgb", in: show)
        XCTAssertEqual(show.fixtures[0].modeID, "rgb")
        XCTAssertEqual(show.fixtures[0].address, 10)
        XCTAssertEqual(FixtureManager.cells(show, universe: 1)[9].fixtureIDs, ["a"])
        XCTAssertEqual(FixtureManager.cells(show, universe: 1)[11].fixtureIDs, ["a"])
        XCTAssertTrue(FixtureManager.cells(show, universe: 1)[12].fixtureIDs.isEmpty)
        XCTAssertThrowsError(try FixtureManager.setMode("a", modeID: "missing", in: show))
        XCTAssertThrowsError(try FixtureManager.setMode("a", modeID: "rgb", in: {
            var parked = show
            parked.fixtures[0].address = 511
            return parked
        }()))
    }

    func testAddressHitTesting() {
        let hit = { (x: Double, y: Double) in
            FixtureManager.address(atX: x, y: y, columns: 32, originX: 0, originY: 0, cellWidth: 10, cellHeight: 10, gapX: 1, gapY: 1)
        }
        XCTAssertEqual(hit(0, 0), 1)
        XCTAssertEqual(hit(9.9, 0), 1)
        XCTAssertNil(hit(10, 0))
        XCTAssertEqual(hit(11, 0), 2)
        XCTAssertEqual(hit(0, 11), 33)
        XCTAssertNil(hit(0, Double(16 * 11)))
        XCTAssertNil(hit(-1, 0))
    }

    func testCommandLineUsesFixtureNumbers() {
        let a = Fixture(id: "a", typeID: "t", modeID: "m", universe: 1, address: 1, number: 4)
        let b = Fixture(id: "b", typeID: "t", modeID: "m", universe: 1, address: 2, number: 1)
        let selection = ConsoleCommand.parse("1 + 4")!
        XCTAssertEqual(ConsoleCommand.fixtureIDs(selection, fixtures: [a, b]), ["b", "a"])
        let byID = ConsoleCommand.parse("2")!
        XCTAssertEqual(ConsoleCommand.fixtureIDs(byID, fixtures: [Fixture(id: "2", typeID: "t", modeID: "m", universe: 1, address: 1, number: 9)]), ["2"])
    }

    func testAddRejectsAnUnknownMode() {
        XCTAssertThrowsError(try FixtureManager.add(typeID: "dimmer", modeID: "nope", name: "X", count: 1, universe: 1, to: DemoShow.make()))
        XCTAssertThrowsError(try FixtureManager.add(typeID: "dimmer", modeID: "1ch", name: "X", count: 0, universe: 1, to: DemoShow.make()))
    }
}
