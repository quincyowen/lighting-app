import XCTest
@testable import LightEngine

final class MCPSetIntensityTests: XCTestCase {
    func testSetIntensity() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(e.setIntensity(targets: ["movers", "w1", "nope"], level: 0.75), ["m1", "m2", "w1"])
        XCTAssertEqual(MCPRig.level(e, "m2", "dimmer"), 0.75)
        XCTAssertEqual(e.setIntensity(targets: ["w2"], level: 3), ["w2"])
        XCTAssertEqual(MCPRig.level(e, "w2", "dimmer"), 1)
        XCTAssertTrue(e.programmerEnabled)
        XCTAssertEqual(e.setIntensity(targets: ["nope"], level: 0.5), [])
    }

    func testToolCall() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(MCPSetIntensityTool.call(e, ["targets": ["washes"], "level": 0.5]), .ok("Intensity 50% on 2 fixtures: w1, w2"))
        XCTAssertEqual(MCPSetIntensityTool.call(e, ["targets": ["hz"], "level": 1]), .ok("Intensity 100% on 1 fixture: hz"))
        XCTAssertEqual(MCPSetIntensityTool.call(e, ["targets": ["washes"], "level": 1.5]), .fail("level must be <= 1"))
        XCTAssertEqual(MCPSetIntensityTool.call(e, ["targets": ["x"], "level": 0.2]), .fail("No dimmer on: x"))
        XCTAssertEqual(MCPRig.level(e, "w1", "dimmer"), 0.5)
    }
}
