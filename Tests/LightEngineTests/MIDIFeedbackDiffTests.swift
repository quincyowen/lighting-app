import XCTest
@testable import LightEngine

final class MIDIFeedbackDiffTests: XCTestCase {
    private func engine() throws -> Engine {
        let type = FixtureType(id: "dim", name: "Dim", modes: [
            FixtureMode(id: "d", name: "D", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
        ])
        let show = Show(
            name: "Diff",
            fixtureTypes: [type],
            fixtures: [Fixture(id: "x", typeID: "dim", modeID: "d", universe: 1, address: 1)],
            cues: [Cue(id: "c", name: "C", fadeIn: 0, fadeOut: 0, fixtureValues: ["x": ["dimmer": CueCell(value: 1)]])],
            playbacks: [
                Playback(id: "a", name: "A", priority: 5, cueIDs: ["c"], moveInBlack: false),
                Playback(id: "b", name: "B", priority: 6, cueIDs: ["c"], moveInBlack: false),
                Playback(id: "z", name: "Z", priority: 7, cueIDs: ["c"], moveInBlack: false),
            ],
            pages: [Page(id: 1, name: "Main", playbackIDs: ["a", "b"]), Page(id: 2, name: "Solo", playbackIDs: ["z"])]
        )
        return try Engine(show: show)
    }

    func testSendsOnlyChanges() throws {
        let e = try engine()
        try e.setFader("a", 0.5)
        try e.setFader("b", 1)
        XCTAssertEqual(e.midiFeedbackChanges(channel: 1, firstNote: 36, firstController: 1),
                       [[0xB0, 1, 64], [0xB0, 2, 127], [0x90, 36, 0], [0x90, 37, 0]])
        XCTAssertEqual(e.midiFeedbackChanges(channel: 1, firstNote: 36, firstController: 1), [])
        try e.go("b")
        XCTAssertEqual(e.midiFeedbackChanges(channel: 1, firstNote: 36, firstController: 1), [[0x90, 37, 127]])
        try e.setFader("a", 0)
        XCTAssertEqual(e.midiFeedbackChanges(channel: 1, firstNote: 36, firstController: 1), [[0xB0, 1, 0]])
        e.resetMIDIFeedback()
        XCTAssertEqual(e.midiFeedbackChanges(channel: 1, firstNote: 36, firstController: 1).count, 4)
    }

    func testPageChangeTurnsOffLeftovers() throws {
        let e = try engine()
        try e.setFader("a", 1)
        try e.setFader("b", 1)
        try e.go("a")
        try e.go("b")
        XCTAssertEqual(e.midiFeedbackChanges(channel: 2, firstNote: 0, firstController: 10).count, 4)
        try e.setFader("z", 0)
        try e.setPage(2)
        XCTAssertEqual(e.midiFeedbackChanges(channel: 2, firstNote: 0, firstController: 10),
                       [[0xB1, 10, 0], [0xB1, 11, 0], [0x91, 0, 0], [0x91, 1, 0]])
    }
}
