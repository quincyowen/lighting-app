import XCTest
@testable import LightEngine

final class MCPSetIntensityTextTests: XCTestCase {
    func testLevelText() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(MCPSetIntensityTool.call(e, ["targets": ["washes"], "level_text": "50%"]), .ok("Intensity 50% on 2 fixtures: w1, w2"))
        XCTAssertEqual(MCPRig.level(e, "w2", "dimmer"), 0.5)
        XCTAssertEqual(MCPSetIntensityTool.call(e, ["targets": ["w1"], "level_text": "full"]), .ok("Intensity 100% on 1 fixture: w1"))
        XCTAssertEqual(MCPSetIntensityTool.call(e, ["targets": ["w1"], "level_text": "off"]), .ok("Intensity 0% on 1 fixture: w1"))
        XCTAssertEqual(MCPSetIntensityTool.call(e, ["targets": ["w1"], "level_text": "75"]), .ok("Intensity 75% on 1 fixture: w1"))
    }

    func testNumberWinsAndErrors() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(MCPSetIntensityTool.call(e, ["targets": ["w1"], "level": 0.25, "level_text": "full"]), .ok("Intensity 25% on 1 fixture: w1"))
        XCTAssertEqual(MCPSetIntensityTool.call(e, ["targets": ["w1"], "level_text": "bright"]), .fail("Not a level: bright"))
        XCTAssertEqual(MCPSetIntensityTool.call(e, ["targets": ["w1"]]), .fail("missing level"))
        XCTAssertTrue(MCPSetIntensityTool.call(e, ["targets": ["w1"], "level_text": 5]).isError)
        XCTAssertEqual(MCPSetIntensityTool.call(e, ["targets": ["x"], "level_text": "full"]), .fail("No dimmer on: x"))
    }
}
