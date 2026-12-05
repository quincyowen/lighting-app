import XCTest
@testable import LightEngine

final class OperatorDeskTests: XCTestCase {
    func testDemoShowLoadsWithoutConflicts() throws {
        let show = DemoShow.make()
        XCTAssertEqual(show.name, "Demo Show")
        XCTAssertEqual(show.settings.outputProtocol, .loopback)
        XCTAssertEqual(show.fixtures.map(\.id), ["front-1", "front-2", "front-3", "front-4", "house-1", "house-2", "mover-1", "mover-2", "haze"])
        XCTAssertEqual(Set(show.fixtureTypes.map(\.id)), ["par-rgbw", "dimmer", "mh-wash", "haze"])
        XCTAssertTrue(OperatorPatch.conflicts(in: show).isEmpty)
        let engine = try Engine(show: show)
        XCTAssertEqual(engine.fixtures(inGroup: "front"), ["front-1", "front-2", "front-3", "front-4"])
        XCTAssertEqual(engine.fixtures(inGroup: "house"), ["house-1", "house-2"])
        XCTAssertEqual(engine.fixtures(inGroup: "movers"), ["mover-1", "mover-2"])
        XCTAssertEqual(engine.dmx(universe: 1, address: 1), 0)
    }

    func testAddEditRemoveAndConflicts() throws {
        var show = DemoShow.make()
        let clash = PatchRequest(typeID: "dimmer", modeID: "1ch", name: "Clash", count: 1, universe: 1, address: 1)
        XCTAssertFalse(OperatorPatch.plan(clash, in: show).ok)
        XCTAssertTrue(OperatorPatch.plan(clash, in: show).conflicts.contains { $0.message.contains("conflict") })
        XCTAssertThrowsError(try OperatorPatch.add(clash, to: show))

        let free = PatchRequest(typeID: "par-rgb", modeID: "standard", name: "Side", count: 2, universe: 1, address: 300)
        let planned = OperatorPatch.plan(free, in: show)
        XCTAssertTrue(planned.ok)
        XCTAssertEqual(planned.placements.map(\.address), [300, 304])
        show = try OperatorPatch.add(free, to: show)
        XCTAssertTrue(show.fixtureTypes.contains { $0.id == "par-rgb" })
        XCTAssertEqual(show.fixtures.first { $0.id == "side-1" }?.address, 300)
        XCTAssertEqual(show.fixtures.first { $0.id == "side-2" }?.address, 304)

        let blocked = OperatorPatch.changing("side-2", name: "Side 2", universe: 1, address: 1, sharedAddress: false, in: show)
        XCTAssertFalse(blocked.ok)
        XCTAssertThrowsError(try OperatorPatch.update(show: show, id: "side-2", name: "Side 2", universe: 1, address: 1, sharedAddress: false))

        show = try OperatorPatch.update(show: show, id: "side-2", name: "Side B", universe: 1, address: 320, sharedAddress: false)
        XCTAssertEqual(show.fixtures.first { $0.id == "side-2" }?.name, "Side B")
        XCTAssertEqual(show.fixtures.first { $0.id == "side-2" }?.address, 320)

        show = try OperatorPatch.add(PatchRequest(typeID: "dimmer", modeID: "1ch", name: "A", count: 1, universe: 2, address: 10, sharedAddress: true), to: show)
        show = try OperatorPatch.add(PatchRequest(typeID: "dimmer", modeID: "1ch", name: "B", count: 1, universe: 2, address: 10, sharedAddress: true), to: show)
        let shared = OperatorPatch.conflicts(in: show)
        XCTAssertEqual(shared.count, 1)
        XCTAssertTrue(shared[0].shared)
        XCTAssertNoThrow(try Engine(show: show))

        show = OperatorPatch.remove(ids: ["front-1", "side-1"], from: show)
        XCTAssertNil(show.fixtures.first { $0.id == "front-1" })
        XCTAssertFalse(show.groups.first { $0.id == "front" }?.fixtureIDs.contains("front-1") ?? true)
        XCTAssertNoThrow(try Engine(show: show))
    }

    func testProgrammerIntensityAndColor() throws {
        let engine = try Engine(show: DemoShow.make())
        XCTAssertEqual(engine.setProgrammerIntensity(targets: ["front", "haze"], level: 1), ["front-1", "front-2", "front-3", "front-4", "haze"])
        XCTAssertEqual(engine.setProgrammerColor(targets: ["front", "house"], red: 0, green: 0.5, blue: 1), ["front-1", "front-2", "front-3", "front-4"])
        XCTAssertEqual(engine.programmerSnapshot()["front-1"]?["dimmer"], 1)
        XCTAssertEqual(engine.programmerSnapshot()["front-1"]?["blue"], 1)
        XCTAssertEqual(engine.programmerSnapshot()["front-1"]?["green"], 0.5)
        XCTAssertEqual(engine.programmerSnapshot()["front-1"]?["white"], 0)
        XCTAssertNil(engine.programmerSnapshot()["house-1"]?["red"])
        XCTAssertTrue(engine.programmerEnabled)
        engine.setGrandMaster(0.5)
        XCTAssertEqual(engine.value(fixture: "front-1", attribute: "dimmer") ?? -1, 0.5, accuracy: 0.001)
        XCTAssertEqual(engine.value(fixture: "front-1", attribute: "blue") ?? -1, 1, accuracy: 0.001)

        let bar = try Engine(show: try OperatorPatch.add(
            PatchRequest(typeID: "generic-led-bar", modeID: "7cell", name: "Bar", count: 1, universe: 1, address: 401),
            to: DemoShow.make()
        ))
        XCTAssertEqual(bar.setProgrammerIntensity(targets: ["bar"], level: 0.4), ["bar"])
        XCTAssertEqual(bar.programmerSnapshot()["bar"]?["dimmer-1"], 0.4)
        XCTAssertEqual(bar.programmerSnapshot()["bar"]?["dimmer-7"], 0.4)
        XCTAssertEqual(bar.setProgrammerColor(targets: ["bar"], red: 1, green: 0, blue: 0), ["bar"])
        XCTAssertEqual(bar.programmerSnapshot()["bar"]?["red-3"], 1)
        XCTAssertEqual(bar.programmerSnapshot()["bar"]?["blue-3"], 0)
    }

    func testColorMixConvertsCMY() {
        let levels = ColorMix.levels(red: 1, green: 0, blue: 0, attributes: ["cyan", "magenta", "yellow", "white"])
        XCTAssertEqual(levels["cyan"], 0)
        XCTAssertEqual(levels["magenta"], 1)
        XCTAssertEqual(levels["yellow"], 1)
        XCTAssertEqual(levels["white"], 0)
        XCTAssertEqual(ColorMix.role("red-1"), "red")
        XCTAssertNil(ColorMix.role("dimmer"))
    }

    func testRecordGoBackAndClear() throws {
        let engine = try Engine(show: DemoShow.make())
        XCTAssertThrowsError(try OperatorCue.record(show: engine.show, programmer: [:], name: "Empty", fade: 1)) { error in
            XCTAssertEqual(error as? LightError, LightError("The programmer is empty"))
        }
        _ = engine.setProgrammerIntensity(targets: ["front"], level: 1)
        _ = engine.setProgrammerColor(targets: ["front"], red: 0, green: 0, blue: 1)
        let recorded = try OperatorCue.record(show: engine.show, programmer: engine.programmerSnapshot(), name: "Blue Wash", fade: 2)
        XCTAssertEqual(recorded.name, "Blue Wash")
        XCTAssertEqual(recorded.playbackID, "list")
        XCTAssertEqual(recorded.show.playbacks.first { $0.id == "list" }?.name, "Cue list 1")
        let cue = try XCTUnwrap(recorded.show.cues.first { $0.id == recorded.cueID })
        XCTAssertEqual(cue.fadeIn, 2)
        XCTAssertEqual(cue.fadeOut, 2)
        XCTAssertEqual(cue.fixtureValues["front-1"]?["dimmer"]?.value, 1)
        XCTAssertEqual(cue.fixtureValues["front-1"]?["blue"]?.value, 1)
        XCTAssertEqual(recorded.show.playbacks.first { $0.id == recorded.playbackID }?.moveInBlack, false)
        XCTAssertTrue(recorded.show.pages[0].playbackIDs.contains(recorded.playbackID))

        let live = try Engine(show: recorded.show)
        live.clearProgrammer()
        live.setProgrammerEnabled(false)
        live.time = 0
        try live.go(recorded.playbackID)
        XCTAssertLessThan(live.value(fixture: "front-1", attribute: "dimmer") ?? 1, 0.05)
        live.time = 1
        live.tick()
        XCTAssertEqual(live.value(fixture: "front-1", attribute: "dimmer") ?? -1, 0.5, accuracy: 0.08)
        XCTAssertEqual(live.value(fixture: "front-1", attribute: "blue") ?? -1, 0.5, accuracy: 0.08)
        live.time = 2
        live.tick()
        XCTAssertEqual(live.value(fixture: "front-1", attribute: "dimmer") ?? -1, 1, accuracy: 0.05)
        XCTAssertEqual(live.value(fixture: "front-1", attribute: "blue") ?? -1, 1, accuracy: 0.05)

        _ = live.setProgrammerIntensity(targets: ["front"], level: 0.25)
        let second = try OperatorCue.record(show: live.show, programmer: live.programmerSnapshot(), name: "Dim", fade: 2, playbackID: recorded.playbackID)
        let played = try Engine(show: second.show)
        played.time = 0
        try played.go(second.playbackID)
        played.time = 2
        played.tick()
        try played.go(second.playbackID)
        played.time = 3
        played.tick()
        XCTAssertEqual(played.value(fixture: "front-1", attribute: "dimmer") ?? -1, 0.625, accuracy: 0.1)
        try played.back(second.playbackID)
        played.time = 5
        played.tick()
        XCTAssertEqual(played.value(fixture: "front-1", attribute: "dimmer") ?? -1, 1, accuracy: 0.08)
        XCTAssertEqual(played.value(fixture: "front-1", attribute: "blue") ?? -1, 1, accuracy: 0.08)
    }

    func testStockLibraryAndUpdateMerge() throws {
        let blank = Show(
            name: "Untitled Show",
            fixtureTypes: [],
            fixtures: [],
            cues: [],
            playbacks: [],
            pages: [Page(id: 1, name: "Main", playbackIDs: [])]
        )
        let seeded = FixtureTemplates.installingStock(into: blank)
        XCTAssertEqual(seeded.fixtureTypes.map(\.id), FixtureTemplates.stockIDs)
        XCTAssertEqual(FixtureTemplates.installingStock(into: seeded).fixtureTypes.map(\.id), FixtureTemplates.stockIDs)
        XCTAssertNoThrow(try Engine(show: seeded))

        let show = try OperatorPatch.add(
            PatchRequest(typeID: "par-rgb", modeID: "standard", name: "Wash", count: 1, universe: 1, address: 1),
            to: seeded
        )
        let engine = try Engine(show: show)
        _ = engine.setProgrammerIntensity(targets: ["wash"], level: 1)
        _ = engine.setProgrammerColor(targets: ["wash"], red: 1, green: 0, blue: 0)
        let recorded = try OperatorCue.record(show: engine.show, programmer: engine.programmerSnapshot(), name: "", fade: 2)
        XCTAssertEqual(recorded.name, "Cue 1")
        XCTAssertEqual(recorded.show.cues.first?.fixtureValues["wash"]?["dimmer"]?.value, 1)

        engine.clearProgrammer()
        _ = engine.setProgrammerColor(targets: ["wash"], red: 0, green: 1, blue: 0)
        let updated = try OperatorCue.apply(show: recorded.show, cueID: recorded.cueID, programmer: engine.programmerSnapshot(), mode: .update)
        XCTAssertEqual(updated.cues[0].fixtureValues["wash"]?["dimmer"]?.value, 1)
        XCTAssertEqual(updated.cues[0].fixtureValues["wash"]?["green"]?.value, 1)
        XCTAssertEqual(updated.cues[0].fixtureValues["wash"]?["red"]?.value, 0)

        engine.clearProgrammer()
        _ = engine.setIntensity(targets: ["wash"], level: 0.2)
        let merged = try OperatorCue.apply(show: updated, cueID: recorded.cueID, programmer: engine.programmerSnapshot(), mode: .merge)
        XCTAssertEqual(merged.cues[0].fixtureValues["wash"]?["dimmer"]?.value, 1)
        XCTAssertThrowsError(try OperatorCue.apply(show: merged, cueID: recorded.cueID, programmer: [:], mode: .merge))
        XCTAssertThrowsError(try OperatorCue.apply(show: merged, cueID: "missing", programmer: ["wash": ["dimmer": 1]], mode: .update))
    }
}
