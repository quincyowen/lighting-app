import XCTest
@testable import LightEngine

final class EngineBankFeedbackTests: XCTestCase {
    private func engine() throws -> Engine {
        let type = FixtureType(id: "dim", name: "Dim", modes: [
            FixtureMode(id: "d", name: "D", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
        ])
        let ids = (1...10).map { "p\($0)" }
        let show = Show(
            name: "BankFB",
            fixtureTypes: [type],
            fixtures: [Fixture(id: "a", typeID: "dim", modeID: "d", universe: 1, address: 1)],
            cues: [Cue(id: "c", name: "C", fadeIn: 0, fadeOut: 0, fixtureValues: ["a": ["dimmer": CueCell(value: 1)]])],
            playbacks: ids.map { Playback(id: $0, name: $0, priority: 5, cueIDs: ["c"], moveInBlack: false) },
            pages: [Page(id: 1, name: "Main", playbackIDs: ids)]
        )
        let e = try Engine(show: show)
        for id in ids { try e.setFader(id, 0) }
        return e
    }

    func testFollowsSelectedBank() throws {
        let e = try engine()
        try e.setFader("p5", 0.5)
        try e.setFader("p9", 1)
        e.setFaderBank(1, size: 4)
        XCTAssertEqual(e.midiBankFaderFeedback(channel: 1, firstController: 20, size: 4),
                       [[0xB0, 20, 64], [0xB0, 21, 0], [0xB0, 22, 0], [0xB0, 23, 0]])
        e.setFaderBank(2, size: 4)
        XCTAssertEqual(e.midiBankFaderFeedback(channel: 1, firstController: 20, size: 4),
                       [[0xB0, 20, 127], [0xB0, 21, 0], [0xB0, 22, 0], [0xB0, 23, 0]])
    }

    func testControllerLimitAndEmptySize() throws {
        let e = try engine()
        try e.setFader("p1", 1)
        XCTAssertEqual(e.midiBankFaderFeedback(channel: 16, firstController: 126, size: 4), [[0xBF, 126, 127], [0xBF, 127, 0]])
        XCTAssertEqual(e.midiBankFaderFeedback(channel: 1, firstController: 0, size: 0), [])
    }
}
