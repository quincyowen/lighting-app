import XCTest
@testable import LightEngine

final class StageReadbackTests: XCTestCase {
    func testControllingPlaybackFollowsPriority() throws {
        let engine = try testEngine(
            cues: [
                Cue(id: "base", name: "Base", fullRig: true, fixtureValues: [
                    "fw": ["dimmer": CueCell(value: 0.4), "red": CueCell(value: 1)],
                    "sp": ["dimmer": CueCell(value: 0.2)],
                ]),
                Cue(id: "over", fadeIn: 0, fixtureValues: [
                    "fw": ["dimmer": CueCell(value: 1), "blue": CueCell(value: 1)],
                ]),
            ],
            playbacks: [
                Playback(id: "baseline", priority: 10, cueIDs: ["base"], moveInBlack: false, activateAtStartup: true),
                Playback(id: "overlay", priority: 50, cueIDs: ["over"], moveInBlack: false),
            ]
        )
        try engine.start()
        XCTAssertEqual(engine.controllingPlayback(fixture: "fw", attribute: "dimmer"), "baseline")
        XCTAssertEqual(engine.controllingPlayback(fixture: "sp", attribute: "dimmer"), "baseline")

        try engine.go("overlay")
        XCTAssertEqual(engine.controllingPlayback(fixture: "fw", attribute: "dimmer"), "overlay")
        XCTAssertEqual(engine.controllingPlayback(fixture: "fw", attribute: "red"), "baseline")
        XCTAssertEqual(engine.controllingPlayback(fixture: "sp", attribute: "dimmer"), "baseline")

        try engine.setProgrammer(fixture: "sp", attribute: "dimmer", value: 1)
        engine.setProgrammerEnabled(true)
        XCTAssertEqual(engine.controllingPlayback(fixture: "sp", attribute: "dimmer"), Engine.programmerOwnerID)

        try engine.park(fixture: "sp", attribute: "dimmer", value: 0.3)
        XCTAssertEqual(engine.controllingPlayback(fixture: "sp", attribute: "dimmer"), Engine.parkOwnerID)
    }

    func testOlderShowFilesDefaultToLoopbackAndNoStagePosition() throws {
        let json = """
        {"name":"Room","fixtures":[{"id":"a","type":"t","mode":"m","universe":1,"address":1}],
         "fixtureTypes":[{"id":"t","name":"T","modes":[{"id":"m","name":"M","channels":[
            {"attribute":"dimmer","kind":"intensity","resolution":"8","fadeable":true,"defaultValue":0}
         ]}]}],
         "cues":[],"playbacks":[]}
        """.data(using: .utf8)!
        let show = try Show.load(from: json)
        XCTAssertEqual(show.settings.outputProtocol, .loopback)
        XCTAssertEqual(show.settings.outputHost, "127.0.0.1")
        XCTAssertEqual(show.settings.oscPort, 8000)
        XCTAssertTrue(show.settings.storm10.isEmpty)
        XCTAssertNil(show.fixtures[0].stageX)
        XCTAssertEqual(show.settings.adminCode, "2468")

        let fixture = Fixture(id: "a", typeID: "t", modeID: "m", universe: 1, address: 1, stageX: 0.25, stageY: 0.5)
        let encoded = try JSONDecoder().decode(Fixture.self, from: JSONEncoder().encode(fixture))
        XCTAssertEqual(encoded.stageX, 0.25)
        XCTAssertEqual(encoded.stageY, 0.5)
    }

    func testSampleShowRoundTripsStagePositions() throws {
        let show = try Show.load(from: packageRoot().appendingPathComponent("Samples/sample-show.json"))
        XCTAssertEqual(show.settings.outputProtocol, .loopback)
        XCTAssertEqual(show.settings.storm10.map(\.port), [1, 2])
        let again = try JSONDecoder().decode(Show.self, from: JSONEncoder().encode(show))
        XCTAssertEqual(again.fixtures.map(\.stageX), show.fixtures.map(\.stageX))
        XCTAssertEqual(again.settings.outputHost, "127.0.0.1")
    }
}
