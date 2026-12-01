import XCTest
@testable import LightEngine

final class AppLockWiringTests: XCTestCase {
    private func engine() throws -> Engine {
        let type = FixtureType(id: "dim", name: "Dim", modes: [
            FixtureMode(id: "d", name: "D", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
        ])
        let show = Show(
            name: "Lock",
            fixtureTypes: [type],
            fixtures: [Fixture(id: "a", typeID: "dim", modeID: "d", universe: 1, address: 1)],
            cues: [Cue(id: "c", name: "C", fadeIn: 0, fadeOut: 0, fixtureValues: ["a": ["dimmer": CueCell(value: 1)]])],
            playbacks: [
                Playback(id: "house", name: "House", priority: 5, cueIDs: ["c"], moveInBlack: false),
                Playback(id: "stage", name: "Stage", priority: 6, cueIDs: ["c"], moveInBlack: false),
            ],
            pages: [Page(id: 1, name: "Main", playbackIDs: ["house", "stage"])]
        )
        return try Engine(show: show)
    }

    private func active(_ e: Engine, _ id: String) -> Bool {
        e.stream.latest?.playbacks.first { $0.id == id }?.active == true
    }

    func testLockedBlocksOnlyProtectedControls() throws {
        let e = try engine()
        XCTAssertFalse(e.appLocked)
        e.lockApp()
        XCTAssertTrue(e.appLocked)
        XCTAssertEqual(e.controlLog.last?.text, "Locked")
        XCTAssertFalse(try e.lockedPress("stage", down: true, requiresUnlocked: true))
        XCTAssertFalse(active(e, "stage"))
        XCTAssertTrue(try e.lockedPress("house", down: true, requiresUnlocked: false))
        XCTAssertTrue(active(e, "house"))
    }

    func testUnlockNeedsMatchingPIN() throws {
        let e = try engine()
        e.lockApp()
        XCTAssertFalse(e.unlockApp(pin: "1111", storedPIN: "1234"))
        XCTAssertFalse(e.unlockApp(pin: "", storedPIN: ""))
        XCTAssertTrue(e.appLocked)
        XCTAssertTrue(e.unlockApp(pin: "1234", storedPIN: "1234"))
        XCTAssertFalse(e.appLocked)
        XCTAssertEqual(e.controlLog.last?.text, "Unlocked")
        XCTAssertTrue(try e.lockedPress("stage", down: true, requiresUnlocked: true))
        XCTAssertTrue(active(e, "stage"))
    }
}
