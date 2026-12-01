import XCTest
@testable import LightEngine

final class SnapshotPresetWiringTests: XCTestCase {
    private func engine() throws -> Engine {
        let type = FixtureType(id: "spot", name: "Spot", modes: [
            FixtureMode(id: "m", name: "M", channels: [
                ChannelDef(attribute: "dimmer", kind: .intensity),
                ChannelDef(attribute: "pan", kind: .position),
            ]),
        ])
        let show = Show(
            name: "Snap",
            fixtureTypes: [type],
            fixtures: [
                Fixture(id: "a", typeID: "spot", modeID: "m", universe: 1, address: 1),
                Fixture(id: "b", typeID: "spot", modeID: "m", universe: 1, address: 3),
            ],
            cues: [Cue(id: "c", name: "Look", fadeIn: 0, fadeOut: 0, fixtureValues: [
                "a": ["dimmer": CueCell(value: 0.5), "pan": CueCell(value: 0.25)],
                "b": ["dimmer": CueCell(value: 0.8)],
            ])],
            playbacks: [Playback(id: "look", name: "Look", priority: 5, cueIDs: ["c"], moveInBlack: false)],
            pages: [Page(id: 1, name: "Main", playbackIDs: ["look"])]
        )
        return try Engine(show: show)
    }

    func testCaptureLiveLevels() throws {
        let e = try engine()
        try e.go("look")
        XCTAssertEqual(e.captureSnapshot(fixtures: ["a"]), ["a": ["dimmer": 0.5, "pan": 0.25]])
        XCTAssertEqual(e.captureSnapshot(fixtures: ["a", "b"], attributes: ["dimmer"]), ["a": ["dimmer": 0.5], "b": ["dimmer": 0.8]])
        XCTAssertEqual(e.captureSnapshot(fixtures: ["zz"]), [:])
    }

    func testApplyRecallsIntoProgrammer() throws {
        let e = try engine()
        try e.go("look")
        let snap = e.captureSnapshot(fixtures: ["a"], attributes: ["dimmer"])
        try e.release("look")
        e.applySnapshot(snap.merging(["zz": ["dimmer": 1]]) { x, _ in x })
        XCTAssertTrue(e.programmerEnabled)
        XCTAssertEqual(e.programmerSnapshot(), ["a": ["dimmer": 0.5]])
        XCTAssertEqual(e.value(fixture: "a", attribute: "dimmer")!, 0.5, accuracy: 1e-9)
    }
}
