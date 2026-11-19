import XCTest
@testable import LightEngine

final class LinkTests: XCTestCase {
    func testActivatingAAlsoActivatesBButBStaysAlone() throws {
        let engine = try linkedEngine(aLinks: [
            LinkedAction(id: "to-b", playbackID: "b", verb: .activate),
        ], bLinks: [])
        try engine.go("a")
        XCTAssertTrue(active(engine, "a"))
        XCTAssertTrue(active(engine, "b"))
        near(engine.value(fixture: "fw", attribute: "dimmer"), 1)
        near(engine.value(fixture: "sp", attribute: "dimmer"), 1)

        let alone = try linkedEngine(aLinks: [
            LinkedAction(id: "to-b", playbackID: "b", verb: .activate),
        ], bLinks: [])
        try alone.go("b")
        XCTAssertFalse(active(alone, "a"))
        XCTAssertTrue(active(alone, "b"))
        near(alone.value(fixture: "fw", attribute: "dimmer"), 0)
        near(alone.value(fixture: "sp", attribute: "dimmer"), 1)
    }

    func testMutualLinksDoNotLoop() throws {
        let engine = try linkedEngine(aLinks: [
            LinkedAction(id: "to-b", playbackID: "b", verb: .activate),
        ], bLinks: [
            LinkedAction(id: "to-a", playbackID: "a", verb: .activate),
        ])
        try engine.go("a")
        XCTAssertTrue(active(engine, "a"))
        XCTAssertTrue(active(engine, "b"))
        near(engine.value(fixture: "fw", attribute: "dimmer"), 1)
        near(engine.value(fixture: "sp", attribute: "dimmer"), 1)

        let fromB = try linkedEngine(aLinks: [
            LinkedAction(id: "to-b", playbackID: "b", verb: .activate),
        ], bLinks: [
            LinkedAction(id: "to-a", playbackID: "a", verb: .activate),
        ])
        try fromB.go("b")
        XCTAssertTrue(active(fromB, "a"))
        XCTAssertTrue(active(fromB, "b"))
    }

    func testDelayedLinkWaitsForTick() throws {
        let engine = try linkedEngine(aLinks: [
            LinkedAction(id: "later", playbackID: "b", verb: .activate, delay: 2),
        ], bLinks: [])
        engine.time = 0
        try engine.go("a")
        XCTAssertTrue(active(engine, "a"))
        XCTAssertFalse(active(engine, "b"))

        engine.time = 1
        engine.tick()
        XCTAssertFalse(active(engine, "b"))

        engine.time = 2
        engine.tick()
        XCTAssertTrue(active(engine, "b"))
        near(engine.value(fixture: "sp", attribute: "dimmer"), 1)
    }

    func testReleaseLinkReleasesTheOtherPlayback() throws {
        let engine = try linkedEngine(aLinks: [
            LinkedAction(id: "drop-b", when: .release, playbackID: "b", verb: .release),
        ], bLinks: [])
        try engine.go("a")
        try engine.go("b")
        XCTAssertTrue(active(engine, "a"))
        XCTAssertTrue(active(engine, "b"))
        try engine.release("a")
        XCTAssertFalse(active(engine, "a"))
        XCTAssertFalse(active(engine, "b"))
    }

    func testGotoBackAndFaderLinks() throws {
        let engine = try testEngine(
            cues: [
                Cue(id: "c1", fadeIn: 0, links: [
                    LinkedAction(id: "jump", playbackID: "list", verb: .goto, cueNumber: 3),
                    LinkedAction(id: "level", playbackID: "list", verb: .fader, level: 0.25),
                ]),
                Cue(id: "c2", fadeIn: 0, fixtureValues: ["fw": ["dimmer": CueCell(value: 0.4)]]),
                Cue(id: "c3", fadeIn: 0, fixtureValues: ["fw": ["dimmer": CueCell(value: 1)]], links: [
                    LinkedAction(id: "step-back", playbackID: "list", verb: .back),
                ]),
            ],
            playbacks: [
                Playback(id: "list", priority: 10, cueIDs: ["c1", "c2", "c3"], moveInBlack: false, fader: 1),
            ]
        )
        try engine.go("list")
        let snap = try XCTUnwrap(engine.stream.latest?.playbacks.first { $0.id == "list" })
        XCTAssertEqual(snap.cueNumber, 2)
        XCTAssertEqual(snap.fader, 0.25, accuracy: 0.001)
        near(engine.value(fixture: "fw", attribute: "dimmer"), 0.1)
    }

    func testCueLinkDoesNotRunForADifferentCue() throws {
        let engine = try testEngine(
            cues: [
                Cue(id: "home", fadeIn: 0, fixtureValues: ["fw": ["dimmer": CueCell(value: 0.2)]]),
                Cue(id: "mark", fadeIn: 0, fixtureValues: ["fw": ["dimmer": CueCell(value: 1)]], links: [
                    LinkedAction(id: "boost", playbackID: "boost", verb: .activate),
                ]),
                Cue(id: "up", fadeIn: 0, fixtureValues: ["sp": ["dimmer": CueCell(value: 1)]]),
            ],
            playbacks: [
                Playback(id: "list", priority: 10, cueIDs: ["home", "mark"], moveInBlack: false),
                Playback(id: "boost", priority: 20, cueIDs: ["up"], moveInBlack: false),
            ]
        )
        try engine.go("list")
        XCTAssertFalse(active(engine, "boost"))
        try engine.go("list")
        XCTAssertTrue(active(engine, "boost"))
        near(engine.value(fixture: "sp", attribute: "dimmer"), 1)
    }

    func testShowWithoutLinksStillLoads() throws {
        let json = """
        {"name":"Old","cues":[{"id":"c","fixtureValues":{}}],
         "playbacks":[{"id":"p","priority":1,"cues":["c"]}],
         "fixtures":[],"fixtureTypes":[]}
        """.data(using: .utf8)!
        let show = try Show.load(from: json)
        XCTAssertTrue(show.cues[0].links.isEmpty)
        XCTAssertTrue(show.playbacks[0].links.isEmpty)
        let engine = try Engine(show: show)
        try engine.go("p")
        XCTAssertTrue(active(engine, "p"))
    }

    private func linkedEngine(aLinks: [LinkedAction], bLinks: [LinkedAction]) throws -> Engine {
        try testEngine(
            cues: [
                Cue(id: "a", name: "A", fadeIn: 0, fixtureValues: [
                    "fw": ["dimmer": CueCell(value: 1)],
                ], links: aLinks),
                Cue(id: "b", name: "B", fadeIn: 0, fixtureValues: [
                    "sp": ["dimmer": CueCell(value: 1)],
                ], links: bLinks),
            ],
            playbacks: [
                Playback(id: "a", priority: 10, cueIDs: ["a"], moveInBlack: false, button: .toggle),
                Playback(id: "b", priority: 20, cueIDs: ["b"], moveInBlack: false, button: .toggle),
            ]
        )
    }

    private func active(_ engine: Engine, _ id: String) -> Bool {
        guard let playback = engine.stream.latest?.playbacks.first(where: { $0.id == id }) else { return false }
        return playback.active && !playback.releasing
    }
}
