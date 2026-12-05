import XCTest
@testable import LightEngine

final class MCPGetStageTests: XCTestCase {
    func testLineFormat() {
        let f = FixtureRender(id: "fw1", name: "Front Wash 1", stageX: 0.25, stageY: 0.8, red: 1, green: 0.5, blue: 0, dimmer: 0.756,
                              pan: 0.5, tilt: 0.5, mover: false, owner: "baseline", beam: BeamAim(dx: 0, dy: 0.12))
        XCTAssertEqual(MCPGetStageTool.line(f), "fw1 Front Wash 1 at 0.25,0.80: dimmer 76%, rgb 255 128 0, from baseline")
        var g = f
        g.owner = nil
        XCTAssertEqual(MCPGetStageTool.line(g), "fw1 Front Wash 1 at 0.25,0.80: dimmer 76%, rgb 255 128 0")
    }

    func testNothingRenderedYet() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(MCPGetStageTool.call(e, [:]), .fail("Nothing rendered yet"))
    }

    func testStageAfterARender() throws {
        let e = try MCPRig.engine()
        e.time = 0
        e.trySetProgrammer(fixture: "w1", attribute: "dimmer", value: 1)
        e.trySetProgrammer(fixture: "w1", attribute: "red", value: 1)
        e.setProgrammerEnabled(true)
        e.tick()
        let frame = try XCTUnwrap(e.rendered)
        let all = MCPGetStageTool.call(e, [:])
        XCTAssertFalse(all.isError)
        XCTAssertEqual(all.text.split(separator: "\n").count, frame.fixtures.count)
        let w1 = try XCTUnwrap(frame.fixtures.first { $0.id == "w1" })
        XCTAssertEqual(MCPGetStageTool.call(e, ["match": " W1 "]), .ok(MCPGetStageTool.line(w1)))
        XCTAssertTrue(MCPGetStageTool.call(e, ["match": "w1"]).text.contains("dimmer 100%, rgb 255 0 0"))
        XCTAssertEqual(MCPGetStageTool.call(e, ["match": "strobe"]), .ok("No fixtures match"))
        XCTAssertTrue(MCPGetStageTool.call(e, ["match": 5]).isError)
    }

    func testBlackoutLineComesFirst() throws {
        let e = try MCPRig.engine()
        e.time = 0
        e.setBlackout(true)
        e.tick()
        let text = MCPGetStageTool.call(e, ["match": "w2"]).text
        XCTAssertTrue(text.hasPrefix("Blackout on\nw2 "), text)
    }
}
