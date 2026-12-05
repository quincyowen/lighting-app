import XCTest
@testable import LightEngine

final class MCPPlaybackTests: XCTestCase {
    private func active(_ e: Engine, _ id: String) -> Bool {
        e.stream.latest?.playbacks.first { $0.id == id }.map { $0.active && !$0.releasing } ?? false
    }

    func testMatchAndGo() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(e.playbackID(matching: "p1"), "p1")
        XCTAssertEqual(e.playbackID(matching: "  worship "), "p2")
        XCTAssertNil(e.playbackID(matching: "Sermon"))
        XCTAssertEqual(MCPPlaybackTool.call(e, ["playback": "Worship", "action": "go"]), .ok("GO Worship"))
        XCTAssertTrue(active(e, "p2"))
        XCTAssertEqual(MCPPlaybackTool.call(e, ["playback": "p2", "action": "release"]), .ok("Released Worship"))
        XCTAssertFalse(active(e, "p2"))
    }

    func testFaderAndErrors() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(MCPPlaybackTool.call(e, ["playback": "walk in", "action": "fader", "level": 0.4]), .ok("Walk In fader 40%"))
        XCTAssertEqual(e.stream.latest?.playbacks.first { $0.id == "p1" }?.fader ?? -1, 0.4, accuracy: 1e-9)
        XCTAssertEqual(MCPPlaybackTool.call(e, ["playback": "p1", "action": "fader"]), .fail("fader needs level"))
        XCTAssertEqual(MCPPlaybackTool.call(e, ["playback": "Sermon", "action": "go"]), .fail("Unknown playback: Sermon"))
        XCTAssertEqual(MCPPlaybackTool.call(e, ["playback": "p1", "action": "stomp"]), .fail("action must be one of go, back, release, fader"))
    }
}
