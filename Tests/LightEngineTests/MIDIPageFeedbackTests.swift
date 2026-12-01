import XCTest
@testable import LightEngine

final class MIDIPageFeedbackTests: XCTestCase {
    private func engine(page: Bool = true) throws -> Engine {
        let type = FixtureType(id: "dim", name: "Dim", modes: [
            FixtureMode(id: "d", name: "D", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
        ])
        let show = Show(
            name: "Feedback",
            fixtureTypes: [type],
            fixtures: [Fixture(id: "x", typeID: "dim", modeID: "d", universe: 1, address: 1)],
            cues: [Cue(id: "c", name: "C", fadeIn: 0, fadeOut: 0, fixtureValues: ["x": ["dimmer": CueCell(value: 1)]])],
            playbacks: [
                Playback(id: "a", name: "A", priority: 5, cueIDs: ["c"], moveInBlack: false),
                Playback(id: "b", name: "B", priority: 6, cueIDs: ["c"], moveInBlack: false),
            ],
            pages: page ? [Page(id: 1, name: "Main", playbackIDs: ["a", "b"])] : []
        )
        return try Engine(show: show)
    }

    func testNotesFollowActivePlaybacks() throws {
        let e = try engine()
        try e.setFader("a", 0.5)
        try e.setFader("b", 1)
        try e.go("b")
        XCTAssertEqual(e.midiPageFeedback(channel: 1, firstNote: 36), [[0x90, 36, 0], [0x90, 37, 127]])
        XCTAssertEqual(e.midiPageFeedback(channel: 1, firstNote: 127), [[0x90, 127, 0]])
        try e.release("b")
        XCTAssertEqual(e.midiPageFeedback(channel: 16, firstNote: 0), [[0x9F, 0, 0], [0x9F, 1, 0]])
    }

    func testFaderCCsAndNoPage() throws {
        let e = try engine()
        try e.setFader("a", 0.5)
        try e.setFader("b", 1)
        XCTAssertEqual(e.midiFaderFeedback(channel: 2, firstController: 1), [[0xB1, 1, 64], [0xB1, 2, 127]])
        let none = try engine(page: false)
        XCTAssertEqual(none.midiPageFeedback(channel: 1, firstNote: 0), [])
        XCTAssertEqual(none.midiFaderFeedback(channel: 1, firstController: 0), [])
    }
}
