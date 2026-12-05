import XCTest
@testable import LightEngine

final class LiveLayoutTests: XCTestCase {
    func testHitFindsTheBodyTheHandleAndTheFrameBehind() {
        let frame = LiveFrame(id: "box", title: "Looks", kind: "frame", x: 0, y: 0, width: 400, height: 200)
        let button = LiveFrame(id: "go", title: "Wash", kind: "button", x: 16, y: 24, width: 144, height: 64)
        let controls = [frame, button]
        XCTAssertEqual(LiveLayout.hit(x: 40, y: 40, controls: controls, editing: true), .body("go"))
        XCTAssertEqual(LiveLayout.hit(x: 159, y: 87, controls: controls, editing: true), .resize("go"))
        XCTAssertEqual(LiveLayout.hit(x: 159, y: 87, controls: controls, editing: false), .body("go"))
        XCTAssertEqual(LiveLayout.hit(x: 300, y: 150, controls: controls, editing: true), .body("box"))
        XCTAssertEqual(LiveLayout.hit(x: 500, y: 10, controls: controls, editing: true), .miss)
    }

    func testResizeSnapsAndKeepsAFaderFullSize() {
        let fader = LiveFrame(id: "f", title: "Haze", kind: "fader", x: 0, y: 0, width: 88, height: 280)
        let shrunk = LiveLayout.resized(fader, width: 10, height: 40)
        XCTAssertEqual(shrunk.width, 64)
        XCTAssertEqual(shrunk.height, 200)
        let nudged = LiveLayout.resized(fader, width: 100, height: 291)
        XCTAssertEqual(nudged.width, 104)
        XCTAssertEqual(nudged.height, 288)
    }

    func testMovePrefersANearbyEdgeThenTheGrid() {
        let neighbor = LiveFrame(id: "n", title: "Other", kind: "button", x: 20, y: 48, width: 144, height: 64)
        let button = LiveFrame(id: "b", title: "Wash", kind: "button", x: 0, y: 0, width: 144, height: 64)
        let guided = LiveLayout.moved(button, x: 18, y: 11, among: [neighbor, button])
        XCTAssertEqual(guided.x, 20)
        XCTAssertEqual(guided.y, 8)
        let gridded = LiveLayout.moved(button, x: 10, y: 30, among: [neighbor, button])
        XCTAssertEqual(gridded.x, 8)
        XCTAssertEqual(gridded.y, 32)
    }

    func testMovingIntoAFrameJoinsThatExclusiveGroup() {
        let box = LiveFrame(id: "box", title: "Worship", kind: "frame", x: 0, y: 0, width: 400, height: 160)
        let parked = LiveFrame(id: "a", title: "Wash", kind: "button", playbackID: "wash", x: 16, y: 40, width: 144, height: 64, section: "Worship")
        let loose = LiveFrame(id: "b", title: "Preach", kind: "button", playbackID: "preach", x: 500, y: 40, width: 144, height: 64)
        let joined = LiveLayout.moved(loose, x: parked.x + parked.width, y: parked.y, among: [box, parked, loose])
        XCTAssertEqual(joined.x, parked.x + parked.width)
        XCTAssertEqual(joined.section, "Worship")
        let tiles = [parked, joined].map {
            LiveTile(id: $0.id, playbackID: $0.playbackID ?? $0.id, frame: $0.section, x: $0.x, y: $0.y, width: $0.width, height: $0.height)
        }
        XCTAssertEqual(Set(LiveBoardMath.siblings(of: "preach", in: tiles)), ["wash"])
    }

    func testPointerRulesAreToggleFlashAndEdit() {
        XCTAssertEqual(LiveLayout.pointer(kind: "button", down: true, editing: false), LiveLayout.Pointer(fire: true, down: true))
        XCTAssertEqual(LiveLayout.pointer(kind: "button", down: false, editing: false), LiveLayout.Pointer(fire: false, down: false))
        XCTAssertEqual(LiveLayout.pointer(kind: "flash", down: true, editing: false), LiveLayout.Pointer(fire: true, down: true))
        XCTAssertEqual(LiveLayout.pointer(kind: "flash", down: false, editing: false), LiveLayout.Pointer(fire: true, down: false))
        XCTAssertEqual(LiveLayout.pointer(kind: "flash", down: true, editing: true), LiveLayout.Pointer(fire: false, down: false))
        XCTAssertEqual(LiveLayout.behavior(kind: "flash"), .flash)
        XCTAssertEqual(LiveLayout.behavior(kind: "button"), .toggle)
    }

    func testDropTokensRoundTrip() {
        XCTAssertEqual(LiveLayout.parseDrop("preset:warm"), .preset("warm"))
        XCTAssertEqual(LiveLayout.parseDrop(" cue:chorus "), .cue("chorus"))
        XCTAssertEqual(LiveLayout.parseDrop("playback:movers"), .playback("movers"))
        XCTAssertNil(LiveLayout.parseDrop("folder:Looks"))
        XCTAssertNil(LiveLayout.parseDrop("preset:"))
        XCTAssertEqual(LiveLayout.Drop.preset("warm").token, "preset:warm")
    }

    func testDroppingAPresetCreatesAButtonThatFiresIt() throws {
        var show = rig()
        show.presets = [Preset(id: "wash", name: "Wash", fixtureValues: ["a": ["dimmer": CueCell(value: 0.4)]])]
        LiveLayout.insert(drop: .preset("wash"), kind: nil, name: nil, x: 16, y: 24, pageID: 1, into: &show)
        let frame = try XCTUnwrap(show.pages[0].frames.first)
        XCTAssertEqual(frame.title, "Wash")
        XCTAssertEqual(frame.kind, "button")
        XCTAssertEqual(frame.width, LiveLayout.buttonSize.width)
        XCTAssertEqual(frame.height, LiveLayout.buttonSize.height)
        let playbackID = try XCTUnwrap(frame.playbackID)
        let engine = try Engine(show: show)
        try engine.press(playbackID, down: true)
        engine.time = 1
        engine.tick()
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer") ?? -1, 0.4, accuracy: 0.02)
        XCTAssertEqual(engine.stream.latest?.playbacks.first { $0.id == playbackID }?.active, true)
    }

    func testDroppingACueOrPlaybackCreatesAButtonAndASecondDropDoesNotStack() throws {
        var show = rig()
        show.cues = [Cue(id: "chorus", name: "Chorus", fadeIn: 0, fadeOut: 0, fixtureValues: ["a": ["dimmer": CueCell(value: 1)]])]
        show.playbacks = [Playback(id: "movers", name: "Movers", priority: 30, cueIDs: ["chorus"], moveInBlack: false, button: .flash)]
        show.pages[0].playbackIDs = ["movers"]
        LiveLayout.insert(drop: .playback("movers"), kind: nil, name: nil, x: 16, y: 24, pageID: 1, into: &show)
        LiveLayout.insert(drop: .playback("movers"), kind: nil, name: nil, x: 200, y: 24, pageID: 1, into: &show)
        XCTAssertEqual(show.pages[0].frames.filter { $0.playbackID == "movers" }.count, 1)
        XCTAssertEqual(show.pages[0].frames.first?.kind, "flash")
        let before = show.cues.count
        LiveLayout.insert(drop: .cue("chorus"), kind: nil, name: nil, x: 400, y: 24, pageID: 1, into: &show)
        XCTAssertEqual(show.cues.count, before)
        let cueButton = try XCTUnwrap(show.pages[0].frames.last)
        XCTAssertEqual(cueButton.title, "Chorus")
        let playback = try XCTUnwrap(show.playbacks.first { $0.id == cueButton.playbackID })
        XCTAssertEqual(playback.cueIDs, ["chorus"])
    }

    func testANewFaderIsFullSizeAndAssignsADroppedPreset() throws {
        var show = rig()
        show.presets = [Preset(id: "haze", name: "Haze", fixtureValues: ["a": ["dimmer": CueCell(value: 0.7)]])]
        LiveLayout.insert(drop: nil, kind: "fader", name: "Fader", x: 16, y: 16, pageID: 1, into: &show)
        let frame = try XCTUnwrap(show.pages[0].frames.first)
        XCTAssertEqual(frame.kind, "fader")
        XCTAssertEqual(frame.width, LiveLayout.faderSize.width)
        XCTAssertEqual(frame.height, LiveLayout.faderSize.height)
        XCTAssertGreaterThanOrEqual(frame.height, LiveLayout.minimumSize(kind: "fader").height)
        LiveLayout.assign(.preset("haze"), to: frame.id, in: &show)
        XCTAssertEqual(show.pages[0].frames[0].title, "Haze")
        let cueID = try XCTUnwrap(show.playbacks.first?.cueIDs.first)
        XCTAssertEqual(show.cues.first { $0.id == cueID }?.fixtureValues["a"]?["dimmer"]?.value, 0.7)
    }

    func testPinnedUtilitiesShowOnEveryPageAndRoundTripInTheShowFile() throws {
        var show = DemoShow.make()
        show.pages.append(Page(id: 2, name: "Band", playbackIDs: []))
        show = LiveLayout.ensuring(show)
        let again = LiveLayout.ensuring(show)
        XCTAssertEqual(again, show)

        let pageTwo = LiveLayout.visible(on: 2, pages: show.pages)
        XCTAssertTrue(pageTwo.contains { $0.id == LiveLayout.houseID && $0.pinned })
        XCTAssertTrue(pageTwo.contains { $0.id == LiveLayout.hazeID && $0.kind == "fader" && $0.pinned })
        XCTAssertTrue(pageTwo.contains { $0.id == LiveLayout.blackoutID && $0.kind == "blackout" && $0.pinned })
        XCTAssertTrue(pageTwo.contains { $0.groupID == "front" && $0.kind == "groupMaster" && $0.pinned })
        XCTAssertEqual(pageTwo.first { $0.id == LiveLayout.hazeID }?.height, LiveLayout.faderSize.height)
        XCTAssertGreaterThanOrEqual(pageTwo.first { $0.id == LiveLayout.hazeID }?.height ?? 0, 200)

        let house = try XCTUnwrap(show.cues.first { $0.id == "live-house-cue" })
        XCTAssertEqual(house.fixtureValues["house-1"]?["dimmer"]?.value, 1)
        XCTAssertEqual(house.fixtureValues["house-2"]?["dimmer"]?.value, 1)
        let haze = try XCTUnwrap(show.cues.first { $0.id == "live-haze-cue" })
        XCTAssertEqual(haze.fixtureValues["haze"]?["dimmer"]?.value, 1)

        let data = try JSONEncoder().encode(show)
        let loaded = try JSONDecoder().decode(Show.self, from: data)
        XCTAssertEqual(loaded.pages, show.pages)
        let saved = try Show.load(from: data)
        XCTAssertEqual(saved.pages.flatMap(\.frames).first { $0.id == LiveLayout.blackoutID }?.pinned, true)
        XCTAssertEqual(saved.pages.flatMap(\.frames).first { $0.groupID == "house" }?.kind, "groupMaster")
    }

    func testUnassignedPlaybacksLandInAFrameWithAGapUntilTheyArePushedTogether() throws {
        var show = rig()
        show.playbacks = [
            Playback(id: "wash", name: "Wash", priority: 10, cueIDs: [], moveInBlack: false, button: .toggle),
            Playback(id: "preach", name: "Preach", priority: 10, cueIDs: [], moveInBlack: false, button: .toggle),
        ]
        show.pages[0].playbackIDs = ["wash", "preach"]
        show = LiveLayout.ensuring(show)
        let looks = show.pages[0].frames.filter { $0.section == "Looks" && $0.kind == "button" }
        XCTAssertEqual(looks.count, 2)
        XCTAssertEqual(looks[1].x, looks[0].x + looks[0].width + LiveLayout.grid)
        let tiles = looks.map {
            LiveTile(id: $0.id, playbackID: $0.playbackID ?? $0.id, frame: $0.section, x: $0.x, y: $0.y, width: $0.width, height: $0.height)
        }
        XCTAssertEqual(LiveBoardMath.siblings(of: "wash", in: tiles), [])
        let elsewhere = LiveLayout.visible(on: 2, pages: show.pages + [Page(id: 2, name: "Other", playbackIDs: [])])
        XCTAssertTrue(elsewhere.contains { $0.id == LiveLayout.blackoutID })
        XCTAssertFalse(elsewhere.contains { $0.section == "Looks" })
    }

    func testRelabelRecolorAndDelete() {
        let button = LiveFrame(id: "b", title: "Wash", kind: "button", x: 0, y: 0, width: 144, height: 64, color: "3d6b4f")
        XCTAssertEqual(LiveLayout.relabeled(button, title: "Sermon").title, "Sermon")
        XCTAssertEqual(LiveLayout.recolored(button, color: "#C4A15A").color, "c4a15a")
        XCTAssertEqual(LiveLayout.deleted([button], id: "b"), [])
    }

    func testRecordingIgnoresBoardPlaybacks() throws {
        let show = LiveLayout.ensuring(DemoShow.make())
        XCTAssertTrue(show.playbacks.contains { LiveLayout.isBoardPlayback($0.id) })
        let engine = try Engine(show: show)
        XCTAssertFalse(engine.setProgrammerIntensity(targets: ["front"], level: 1).isEmpty)
        let recorded = try OperatorCue.record(show: engine.show, programmer: engine.programmerSnapshot(), name: "Blue Wash", fade: 0)
        XCTAssertEqual(recorded.playbackID, "list")
        XCTAssertEqual(recorded.show.playbacks.first { $0.id == "list" }?.name, "Cue list 1")
    }

    func testPressingATouchingBoardButtonReleasesItsSibling() throws {
        var show = rig()
        show.presets = [
            Preset(id: "wash", name: "Wash", fixtureValues: ["a": ["dimmer": CueCell(value: 0.2)]]),
            Preset(id: "preach", name: "Preach", fixtureValues: ["a": ["dimmer": CueCell(value: 0.8)]]),
        ]
        LiveLayout.insert(drop: .preset("wash"), kind: "button", name: nil, x: 0, y: 0, pageID: 1, into: &show)
        let first = try XCTUnwrap(show.pages[0].frames.first)
        LiveLayout.insert(drop: .preset("preach"), kind: "button", name: nil, x: first.x + first.width, y: first.y, pageID: 1, into: &show)
        let second = try XCTUnwrap(show.pages[0].frames.last)
        XCTAssertEqual(second.x, first.x + first.width)
        XCTAssertEqual(first.section, second.section)
        let engine = try Engine(show: show)
        try engine.press(first.playbackID ?? "", down: true)
        engine.time = 1
        engine.tick()
        try engine.press(second.playbackID ?? "", down: true)
        engine.time = 2
        engine.tick()
        XCTAssertEqual(engine.stream.latest?.playbacks.first { $0.id == first.playbackID }?.active, false)
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer") ?? -1, 0.8, accuracy: 0.02)
    }

    private func rig() -> Show {
        let type = FixtureType(id: "dim", name: "Dim", modes: [
            FixtureMode(id: "d", name: "D", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
        ])
        return Show(
            name: "Rig",
            fixtureTypes: [type],
            fixtures: [Fixture(id: "a", typeID: "dim", modeID: "d", universe: 1, address: 1)],
            cues: [],
            playbacks: [],
            pages: [Page(id: 1, name: "Main", playbackIDs: [])]
        )
    }
}
