import XCTest
@testable import LightEngine

final class MCPProgrammerTests: XCTestCase {
    func testClear() throws {
        let e = try MCPRig.engine()
        try e.setProgrammer(fixture: "w1", attribute: "dimmer", value: 1)
        try e.setProgrammer(fixture: "m1", attribute: "dimmer", value: 1)
        XCTAssertEqual(MCPProgrammerTool.call(e, ["action": "clear", "targets": ["movers"]]), .ok("Cleared m1, m2"))
        XCTAssertNil(MCPRig.level(e, "m1", "dimmer"))
        XCTAssertEqual(MCPRig.level(e, "w1", "dimmer"), 1)
        XCTAssertEqual(MCPProgrammerTool.call(e, ["action": "clear", "targets": ["nope"]]), .fail("No fixtures in: nope"))
        XCTAssertEqual(MCPProgrammerTool.call(e, ["action": "clear"]), .ok("Programmer cleared"))
        XCTAssertTrue(e.programmerSnapshot().isEmpty)
    }

    func testBlackoutAndGrandMaster() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(MCPProgrammerTool.call(e, ["action": "blackout_on"]), .ok("Blackout on"))
        XCTAssertTrue(e.blackout)
        XCTAssertEqual(MCPProgrammerTool.call(e, ["action": "blackout_off"]), .ok("Blackout off"))
        XCTAssertFalse(e.blackout)
        XCTAssertEqual(MCPProgrammerTool.call(e, ["action": "grand_master", "level": 0.8]), .ok("Grand master 80%"))
        XCTAssertEqual(e.grandMaster, 0.8, accuracy: 1e-9)
        XCTAssertEqual(MCPProgrammerTool.call(e, ["action": "grand_master"]), .fail("grand_master needs level"))
        XCTAssertEqual(MCPProgrammerTool.call(e, ["action": "dance"]), .fail("action must be one of clear, blackout_on, blackout_off, grand_master"))
    }
}
