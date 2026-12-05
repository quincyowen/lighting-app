import XCTest
@testable import LightEngine

final class MCPSetHazeTests: XCTestCase {
    func testFindAndSetHazers() throws {
        var show = MCPRig.show()
        show.fixtures[0].purpose = "Fog machine"
        let e = try Engine(show: show)
        XCTAssertEqual(e.hazeFixtures(), ["w1", "hz"])
        XCTAssertEqual(e.setHaze(level: 0.1), ["w1", "hz"])
        XCTAssertEqual(MCPRig.level(e, "hz", "dimmer")!, 0.1, accuracy: 1e-9)
        XCTAssertEqual(MCPRig.level(e, "hz", "fan")!, 0.25, accuracy: 1e-9)
        XCTAssertEqual(MCPRig.level(e, "w1", "dimmer")!, 0.1, accuracy: 1e-9)
        e.setHaze(level: 0.6, fan: 2)
        XCTAssertEqual(MCPRig.level(e, "hz", "fan"), 1)
        XCTAssertEqual(try MCPRig.engine().hazeFixtures(), ["hz"])
    }

    func testToolCall() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(MCPSetHazeTool.call(e, ["percent": 5]), .ok("Haze 5% (fan 25%) on hz"))
        XCTAssertEqual(MCPRig.level(e, "hz", "dimmer")!, 0.05, accuracy: 1e-9)
        XCTAssertEqual(MCPSetHazeTool.call(e, ["percent": 0]), .ok("Haze 0% (fan 0%) on hz"))
        XCTAssertEqual(MCPSetHazeTool.call(e, ["percent": 40, "fan_percent": 60]), .ok("Haze 40% (fan 60%) on hz"))
        XCTAssertEqual(MCPSetHazeTool.call(e, ["percent": 120]), .fail("percent must be <= 100"))
        var show = MCPRig.show()
        show.fixtures.removeLast()
        XCTAssertEqual(MCPSetHazeTool.call(try Engine(show: show), ["percent": 5]), .fail("No haze fixtures in the rig"))
    }
}
