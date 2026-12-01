import XCTest
@testable import LightEngine

final class FaderBankWiringTests: XCTestCase {
    private func engine(pages: Bool = true) throws -> Engine {
        let type = FixtureType(id: "dim", name: "Dim", modes: [
            FixtureMode(id: "d", name: "D", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
        ])
        let ids = (1...10).map { "p\($0)" }
        let show = Show(
            name: "Banks",
            fixtureTypes: [type],
            fixtures: [Fixture(id: "a", typeID: "dim", modeID: "d", universe: 1, address: 1)],
            cues: [Cue(id: "c", name: "C", fadeIn: 0, fadeOut: 0, fixtureValues: ["a": ["dimmer": CueCell(value: 1)]])],
            playbacks: ids.map { Playback(id: $0, name: $0, priority: 5, cueIDs: ["c"], moveInBlack: false) },
            pages: pages ? [Page(id: 1, name: "Main", playbackIDs: ids)] : []
        )
        return try Engine(show: show)
    }

    private func fader(_ e: Engine, _ id: String) -> Double? {
        e.stream.latest?.playbacks.first { $0.id == id }?.fader
    }

    func testBankSelectsPlaybacks() throws {
        let e = try engine()
        XCTAssertEqual(e.pagePlaybackIDs().count, 10)
        XCTAssertEqual(e.setFaderBank(1, size: 4), "5-8")
        XCTAssertEqual(e.faderBank, 1)
        XCTAssertEqual(try e.bankFader(2, value: 0.5, size: 4), "p7")
        XCTAssertEqual(fader(e, "p7")!, 0.5, accuracy: 1e-9)
        XCTAssertNil(try e.bankFader(4, value: 0.5, size: 4))
    }

    func testBankClampsAndEmptyPage() throws {
        let e = try engine()
        XCTAssertEqual(e.setFaderBank(9, size: 4), "9-10")
        XCTAssertEqual(e.faderBank, 2)
        XCTAssertEqual(try e.bankFader(1, value: 0.3, size: 4), "p10")
        XCTAssertNil(try e.bankFader(2, value: 1, size: 4))
        XCTAssertEqual(e.setFaderBank(-3), "1-8")
        XCTAssertEqual(e.faderBank, 0)
        let none = try engine(pages: false)
        XCTAssertEqual(none.pagePlaybackIDs(), [])
        XCTAssertEqual(none.setFaderBank(2), "")
        XCTAssertEqual(none.faderBank, 0)
        XCTAssertNil(try none.bankFader(0, value: 1))
    }
}
