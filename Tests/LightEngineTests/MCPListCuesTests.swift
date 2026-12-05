import XCTest
@testable import LightEngine

final class MCPListCuesTests: XCTestCase {
    func testSummaries() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(e.cueSummaries(), [
            CueSummary(id: "c1", name: "Walk In", fadeIn: 0, fixtureCount: 1, playbacks: ["p1"]),
            CueSummary(id: "c2", name: "Worship", fadeIn: 0, fixtureCount: 1, playbacks: ["p2"]),
        ])
        XCTAssertEqual(e.cueSummaries(matching: " WORS ").map { $0.id }, ["c2"])
        XCTAssertEqual(e.cueSummaries(matching: "c1").map { $0.name }, ["Walk In"])
        XCTAssertEqual(e.cueSummaries(matching: "zzz"), [])
        XCTAssertEqual(e.cueSummaries(matching: "  ").count, 2)
    }

    func testTool() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(MCPListCuesTool.call(e, [:]), .ok("c1: Walk In, fade 0.0s, 1 set, in p1\nc2: Worship, fade 0.0s, 1 set, in p2"))
        XCTAssertEqual(MCPListCuesTool.call(e, ["match": "worship"]), .ok("c2: Worship, fade 0.0s, 1 set, in p2"))
        XCTAssertEqual(MCPListCuesTool.call(e, ["match": "nothing"]), .ok("No cues"))
        XCTAssertTrue(MCPListCuesTool.call(e, ["match": 5]).isError)
    }
}
