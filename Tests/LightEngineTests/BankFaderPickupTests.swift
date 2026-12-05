import XCTest
@testable import LightEngine

final class BankFaderPickupTests: XCTestCase {
    private func engine() throws -> Engine {
        let type = FixtureType(id: "dim", name: "Dim", modes: [
            FixtureMode(id: "d", name: "D", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
        ])
        let ids = (1...6).map { "p\($0)" }
        let show = Show(
            name: "Pickup",
            fixtureTypes: [type],
            fixtures: [Fixture(id: "a", typeID: "dim", modeID: "d", universe: 1, address: 1)],
            cues: [Cue(id: "c", name: "C", fadeIn: 0, fadeOut: 0, fixtureValues: ["a": ["dimmer": CueCell(value: 1)]])],
            playbacks: ids.map { Playback(id: $0, name: $0, priority: 5, cueIDs: ["c"], moveInBlack: false) },
            pages: [Page(id: 1, name: "Main", playbackIDs: ids)]
        )
        return try Engine(show: show)
    }

    private func fader(_ e: Engine, _ id: String) -> Double? {
        e.stream.latest?.playbacks.first { $0.id == id }?.fader
    }

    func testTakesOverOnlyAfterCrossing() throws {
        let e = try engine()
        try e.setFader("p1", 0.8)
        XCTAssertNil(try e.bankFaderPickup(0, value: 0.1, size: 4))
        XCTAssertEqual(fader(e, "p1")!, 0.8, accuracy: 1e-9)
        XCTAssertNil(try e.bankFaderPickup(0, value: 0.5, size: 4))
        XCTAssertEqual(fader(e, "p1")!, 0.8, accuracy: 1e-9)
        XCTAssertEqual(try e.bankFaderPickup(0, value: 0.85, size: 4), "p1")
        XCTAssertEqual(fader(e, "p1")!, 0.85, accuracy: 1e-9)
        XCTAssertEqual(try e.bankFaderPickup(0, value: 0.3, size: 4), "p1")
        XCTAssertEqual(fader(e, "p1")!, 0.3, accuracy: 1e-9)
        XCTAssertNil(try e.bankFaderPickup(4, value: 0.3, size: 4))
    }

    func testThresholdBanksAndReset() throws {
        let e = try engine()
        try e.setFader("p6", 0.5)
        e.setFaderBank(1, size: 4)
        XCTAssertEqual(try e.bankFaderPickup(1, value: 0.51, size: 4), "p6")
        XCTAssertEqual(fader(e, "p6")!, 0.51, accuracy: 1e-9)
        XCTAssertNil(try e.bankFaderPickup(2, value: 1, size: 4))
        e.resetFaderPickup()
        try e.setFader("p6", 0.9)
        XCTAssertNil(try e.bankFaderPickup(1, value: 0.2, size: 4))
        XCTAssertEqual(fader(e, "p6")!, 0.9, accuracy: 1e-9)
        XCTAssertEqual(try e.bankFaderPickup(1, value: 1.5, size: 4), "p6")
        XCTAssertEqual(fader(e, "p6")!, 1, accuracy: 1e-9)
    }
}
