import XCTest
@testable import LightEngine

final class MCPListRigTests: XCTestCase {
    func testFixturesAndAttributes() throws {
        let rig = MCPRig.object(MCPListRigTool.call(try MCPRig.engine(), [:]).text)
        let fixtures = rig["fixtures"] as? [[String: Any]] ?? []
        XCTAssertEqual(fixtures.map { $0["id"] as? String }, ["w1", "w2", "m1", "m2", "hz"])
        XCTAssertEqual(fixtures[2]["type"] as? String, "Spot Mover")
        XCTAssertEqual(fixtures[4]["attributes"] as? [String], ["dimmer", "fan"])
        XCTAssertEqual((fixtures[0]["attributes"] as? [String])?.count, 5)
    }

    func testGroupsPlaybacksAndArgs() throws {
        let e = try MCPRig.engine()
        let rig = MCPRig.object(MCPListRigTool.call(e, [:]).text)
        let groups = rig["groups"] as? [[String: Any]] ?? []
        XCTAssertEqual(groups.map { $0["id"] as? String }, ["washes", "movers", "stage"])
        XCTAssertEqual(groups[2]["fixtures"] as? [String], ["w1", "w2", "m1", "m2"])
        XCTAssertEqual(groups[1]["name"] as? String, "Movers")
        let playbacks = rig["playbacks"] as? [[String: Any]] ?? []
        XCTAssertEqual(playbacks.map { $0["name"] as? String }, ["Walk In", "Worship"])
        XCTAssertEqual(MCPListRigTool.call(e, ["verbose": true]), .fail("unknown verbose"))
    }
}
