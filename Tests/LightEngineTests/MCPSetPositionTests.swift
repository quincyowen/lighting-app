import XCTest
@testable import LightEngine

final class MCPSetPositionTests: XCTestCase {
    func testSpreadAndClamp() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(e.setPosition(targets: ["movers"], pan: 0.5, tilt: 0.3, spread: 0.2), ["m1", "m2"])
        XCTAssertEqual(MCPRig.level(e, "m1", "pan")!, 0.4, accuracy: 1e-9)
        XCTAssertEqual(MCPRig.level(e, "m2", "pan")!, 0.6, accuracy: 1e-9)
        XCTAssertEqual(MCPRig.level(e, "m2", "tilt")!, 0.3, accuracy: 1e-9)
        XCTAssertEqual(e.setPosition(targets: ["m1"], pan: 0.95, tilt: nil, spread: 0.5), ["m1"])
        XCTAssertEqual(MCPRig.level(e, "m1", "pan")!, 0.95, accuracy: 1e-9)
        XCTAssertEqual(e.setPosition(targets: ["movers"], pan: 0.95, tilt: nil, spread: -0.5), ["m1", "m2"])
        XCTAssertEqual(MCPRig.level(e, "m1", "pan")!, 1, accuracy: 1e-9)
        XCTAssertEqual(MCPRig.level(e, "m2", "pan")!, 0.7, accuracy: 1e-9)
        XCTAssertEqual(e.setPosition(targets: ["washes"], pan: 0.5, tilt: 0.5), [])
    }

    func testToolCall() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(MCPSetPositionTool.call(e, ["targets": ["stage"], "tilt": 0.8]), .ok("Position set on m1, m2"))
        XCTAssertEqual(MCPRig.level(e, "m1", "tilt")!, 0.8, accuracy: 1e-9)
        XCTAssertEqual(MCPSetPositionTool.call(e, ["targets": ["movers"]]), .fail("Give pan or tilt"))
        XCTAssertEqual(MCPSetPositionTool.call(e, ["targets": ["washes"], "pan": 0.1]), .fail("No pan/tilt on: washes"))
        XCTAssertEqual(MCPSetPositionTool.call(e, ["targets": ["movers"], "pan": 0.1, "spread": 2]), .fail("spread must be <= 1"))
    }
}
