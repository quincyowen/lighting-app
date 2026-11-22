import XCTest
@testable import LightEngine

final class LiveBoardTests: XCTestCase {
    func testADropDoesNotCoverAnExistingButton() {
        let spot = LiveBoardMath.place(x: 4, y: 4, width: 120, height: 36, occupied: [
            (x: 0, y: 0, width: 120, height: 36),
        ])
        let dropped = (spot.0, spot.1, 120.0, 36.0)
        let existing = (0.0, 0.0, 120.0, 36.0)
        let overlaps = dropped.0 < existing.0 + existing.2 && dropped.0 + dropped.2 > existing.0
            && dropped.1 < existing.1 + existing.3 && dropped.1 + dropped.3 > existing.1
        XCTAssertFalse(overlaps)
    }

    func testCrowdedLabelsMoveToTheNextLine() {
        let offsets = LiveBoardMath.labelOffsets([
            (id: "a", x: 10, y: 10),
            (id: "b", x: 14, y: 12),
        ])
        let first = offsets["a"] ?? (0, 0)
        let second = offsets["b"] ?? (0, 0)
        XCTAssertFalse(first.0 == second.0 && first.1 == second.1)
        XCTAssertEqual(Set(offsets.keys), ["a", "b"])
    }

    func testEditGridSnapsToEightPoints() {
        XCTAssertEqual(LiveBoardMath.snap(13), 16)
        XCTAssertEqual(LiveBoardMath.snap(12), 16)
        XCTAssertEqual(LiveBoardMath.snap(11), 8)
    }

    func testTouchingButtonsInOneFrameAreExclusive() {
        let left = LiveTile(id: "a", playbackID: "a", frame: "Worship", x: 0, y: 0, width: 100, height: 36)
        let middle = LiveTile(id: "b", playbackID: "b", frame: "Worship", x: 100, y: 0, width: 100, height: 36)
        let apart = LiveTile(id: "c", playbackID: "c", frame: "Worship", x: 300, y: 0, width: 100, height: 36)
        let otherFrame = LiveTile(id: "d", playbackID: "d", frame: "Haze", x: 100, y: 0, width: 100, height: 36)
        let groups = LiveBoardMath.exclusiveGroups([left, middle, apart, otherFrame])
        XCTAssertEqual(groups.count, 1)
        XCTAssertEqual(Set(groups[0]), ["a", "b"])
        XCTAssertEqual(LiveBoardMath.siblings(of: "c", in: [left, middle, apart]), [])
    }

    func testRankIsPageThenFrameThenButtonThenLatest() {
        XCTAssertGreaterThan(LiveBoardMath.rank(page: 6, frame: 1, button: 1), LiveBoardMath.rank(page: 5, frame: 9, button: 9))
        XCTAssertGreaterThan(LiveBoardMath.rank(page: 5, frame: 6, button: 1), LiveBoardMath.rank(page: 5, frame: 5, button: 9))
        let winner = LiveBoardMath.winner([
            (id: "early", page: 5, frame: 5, button: 5, serial: 1),
            (id: "later", page: 5, frame: 5, button: 5, serial: 4),
            (id: "lower", page: 4, frame: 9, button: 9, serial: 9),
        ])
        XCTAssertEqual(winner, "later")
    }

    func testPressingATouchingButtonCrossfadesOffItsSibling() throws {
        let engine = try boardEngine()
        try engine.press("wash", down: true)
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer") ?? -1, 0.2, accuracy: 0.01)
        try engine.press("preach", down: true)
        XCTAssertEqual(engine.stream.latest?.playbacks.first { $0.id == "wash" }?.active, false)
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer") ?? -1, 0.8, accuracy: 0.01)
    }

    func testSeparateButtonsStackAndAHigherFrameBeatsALaterPress() throws {
        let engine = try boardEngine()
        try engine.press("haze", down: true)
        try engine.press("wash", down: true)
        XCTAssertEqual(engine.stream.latest?.playbacks.first { $0.id == "wash" }?.active, true)
        XCTAssertEqual(engine.stream.latest?.playbacks.first { $0.id == "haze" }?.active, true)
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer") ?? -1, 0.9, accuracy: 0.01)
    }

    func testLeavingAPageReleasesItAndReturningRestoresIt() throws {
        let engine = try boardEngine()
        try engine.press("wash", down: true)
        try engine.setPage(1)
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer") ?? -1, 0, accuracy: 0.01)
        try engine.setPage(0)
        XCTAssertEqual(engine.stream.latest?.playbacks.first { $0.id == "wash" }?.active, true)
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer") ?? -1, 0.2, accuracy: 0.01)
    }

    func testAlwaysActiveWillNotTurnTheLastButtonOff() throws {
        let engine = try boardEngine()
        try engine.press("preach", down: true)
        try engine.press("preach", down: true)
        XCTAssertEqual(engine.stream.latest?.playbacks.first { $0.id == "preach" }?.active, true)
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer") ?? -1, 0.8, accuracy: 0.01)
    }

    private func boardEngine() throws -> Engine {
        let type = FixtureType(id: "dim", name: "Dim", modes: [
            FixtureMode(id: "d", name: "D", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
        ])
        let show = Show(
            name: "Board",
            fixtureTypes: [type],
            fixtures: [Fixture(id: "a", typeID: "dim", modeID: "d", universe: 1, address: 1)],
            cues: [
                Cue(id: "wash-cue", name: "Wash", fadeIn: 0, fadeOut: 0, fixtureValues: ["a": ["dimmer": CueCell(value: 0.2)]]),
                Cue(id: "preach-cue", name: "Preach", fadeIn: 0, fadeOut: 0, fixtureValues: ["a": ["dimmer": CueCell(value: 0.8)]]),
                Cue(id: "haze-cue", name: "Haze", fadeIn: 0, fadeOut: 0, fixtureValues: ["a": ["dimmer": CueCell(value: 0.9)]]),
            ],
            playbacks: [
                Playback(id: "wash", name: "Wash", priority: LiveBoardMath.rank(page: 5, frame: 5, button: 5), cueIDs: ["wash-cue"], moveInBlack: false),
                Playback(id: "preach", name: "Preach", priority: LiveBoardMath.rank(page: 5, frame: 5, button: 5), cueIDs: ["preach-cue"], moveInBlack: false),
                Playback(id: "haze", name: "Haze", priority: LiveBoardMath.rank(page: 5, frame: 8, button: 5), cueIDs: ["haze-cue"], moveInBlack: false),
            ],
            pages: [
                Page(id: 0, name: "Main", playbackIDs: ["wash", "preach", "haze"], frames: [
                    LiveFrame(id: "f", title: "Worship", kind: "frame", x: 0, y: 0, width: 220, height: 80, priority: 5),
                    LiveFrame(id: "w", title: "Wash", playbackID: "wash", x: 0, y: 20, width: 100, height: 36, section: "Worship"),
                    LiveFrame(id: "p", title: "Preach", playbackID: "preach", alwaysOneActive: true, x: 100, y: 20, width: 100, height: 36, section: "Worship"),
                    LiveFrame(id: "h", title: "Haze", playbackID: "haze", x: 400, y: 20, width: 80, height: 36, section: "Haze", priority: 8),
                ], priority: 5),
                Page(id: 1, name: "Other", playbackIDs: [], frames: []),
            ]
        )
        return try Engine(show: show)
    }
}
