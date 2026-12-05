import XCTest
@testable import LightEngine

final class MCPCaptureCueTests: XCTestCase {
    func testCapture() throws {
        let e = try MCPRig.engine()
        try e.setProgrammer(fixture: "w1", attribute: "red", value: 0.25)
        try e.setProgrammer(fixture: "m1", attribute: "pan", value: 0.75)
        let all = e.captureCue(id: "a", name: "All", fade: -1)
        XCTAssertEqual(all.fixtureValues["w1"]?["red"]?.value, 0.25)
        XCTAssertEqual(all.fixtureValues["m1"]?["pan"]?.value, 0.75)
        XCTAssertEqual(all.fadeIn, 0)
        let movers = e.captureCue(id: "m", name: "Movers", fade: 2, targets: ["movers"])
        XCTAssertEqual(Array(movers.fixtureValues.keys), ["m1"])
        XCTAssertEqual(movers.fadeOut, 2)
    }

    func testToolCall() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(MCPCaptureCueTool.call(e, ["name": "Empty"]), .fail("The programmer is empty"))
        try e.setProgrammer(fixture: "w2", attribute: "dimmer", value: 0.6)
        let result = MCPCaptureCueTool.call(e, ["name": "Bridge Big!", "fade": 3])
        XCTAssertFalse(result.isError)
        let cue = try JSONDecoder().decode(Cue.self, from: Data(result.text.utf8))
        XCTAssertEqual(cue.id, "bridge-big")
        XCTAssertEqual(cue.name, "Bridge Big!")
        XCTAssertEqual(cue.fixtureValues["w2"]?["dimmer"]?.value, 0.6)
        let named = try JSONDecoder().decode(Cue.self, from: Data(MCPCaptureCueTool.call(e, ["name": "X", "id": "cue-9"]).text.utf8))
        XCTAssertEqual(named.id, "cue-9")
        XCTAssertEqual(MCPCaptureCueTool.call(e, ["name": "X", "targets": ["movers"]]), .fail("The programmer is empty"))
    }
}
