import XCTest
@testable import LightEngine

final class MCPGetStateTests: XCTestCase {
    func testStateAfterChanges() throws {
        let e = try MCPRig.engine()
        try e.go("p2")
        e.setGrandMaster(0.5)
        try e.setProgrammer(fixture: "w1", attribute: "red", value: 1)
        let result = MCPGetStateTool.call(e, [:])
        XCTAssertFalse(result.isError)
        let state = MCPRig.object(result.text)
        XCTAssertEqual(state["grandMaster"] as? Double, 0.5)
        XCTAssertEqual(state["blackout"] as? Bool, false)
        XCTAssertEqual(state["bpm"] as? Double, 120)
        XCTAssertEqual(((state["programmer"] as? [String: Any])?["w1"] as? [String: Any])?["red"] as? Double, 1)
        let playbacks = state["playbacks"] as? [[String: Any]] ?? []
        XCTAssertEqual(playbacks.map { $0["id"] as? String }, ["p1", "p2"])
        XCTAssertEqual(playbacks.map { $0["active"] as? Bool }, [false, true])
        XCTAssertEqual(playbacks[1]["cue"] as? String, "Worship")
    }

    func testPageAndUnknownArgument() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(MCPRig.object(MCPGetStateTool.call(e, [:]).text)["page"] as? Int, 1)
        e.setBlackout(true)
        XCTAssertEqual(MCPRig.object(MCPGetStateTool.call(e, [:]).text)["blackout"] as? Bool, true)
        XCTAssertEqual(MCPGetStateTool.call(e, ["x": 1]), .fail("unknown x"))
        XCTAssertEqual(MCPGetStateTool.spec.name, "get_state")
    }
}
