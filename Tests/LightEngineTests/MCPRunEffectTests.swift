import XCTest
@testable import LightEngine

final class MCPRunEffectTests: XCTestCase {
    func testStartModulatesPlayingCueAndStopRestoresIt() throws {
        let e = try MCPRig.engine()
        e.time = 0
        try e.go("p1")
        XCTAssertEqual(e.startEffect(id: "breathe", targets: ["washes", "m1"], attribute: "dimmer", waveform: .sine, speedHz: 1, size: 0.2, spread: 0.5), ["w1", "w2", "m1"])
        e.time = 0.25
        e.tick()
        XCTAssertEqual(try XCTUnwrap(e.value(fixture: "w1", attribute: "dimmer")), 0.7, accuracy: 0.001)
        e.time = 0.75
        e.tick()
        XCTAssertEqual(try XCTUnwrap(e.value(fixture: "w1", attribute: "dimmer")), 0.3, accuracy: 0.001)
        e.time = 0
        e.tick()
        XCTAssertEqual(try XCTUnwrap(e.value(fixture: "w1", attribute: "dimmer")), 0.5, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(e.value(fixture: "w2", attribute: "dimmer")), 0.1732, accuracy: 0.001, "spread 0.5 over 3 fixtures puts w2 a sixth of a turn ahead")
        XCTAssertEqual(e.stopEffect(id: "breathe", targets: ["washes"]), ["w1", "w2"])
        e.time = 0
        e.tick()
        XCTAssertEqual(try XCTUnwrap(e.value(fixture: "w1", attribute: "dimmer")), 0.5, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(e.value(fixture: "w2", attribute: "dimmer")), 0, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(e.value(fixture: "m1", attribute: "dimmer")), 0.1732, accuracy: 0.01, "m1's effect was not stopped")
    }

    func testTool() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(MCPRunEffectTool.call(e, ["action": "start", "id": "breathe", "targets": ["washes"], "attribute": "dimmer", "speed_hz": 0.5, "size": 0.3]),
                       .ok("Started effect breathe: sine dimmer at 0.50 Hz, size 0.30 on w1, w2"))
        XCTAssertEqual(MCPRunEffectTool.call(e, ["action": "stop", "id": "breathe", "targets": ["washes"]]), .ok("Stopped effect breathe on w1, w2"))
        XCTAssertEqual(MCPRunEffectTool.call(e, ["action": "start", "id": "x", "targets": ["washes"]]), .fail("start needs an attribute"))
        XCTAssertEqual(MCPRunEffectTool.call(e, ["action": "start", "id": "x", "targets": ["washes"], "attribute": "pan"]), .fail("No pan channel on the targets"))
        XCTAssertEqual(MCPRunEffectTool.call(e, ["action": "stop", "id": "x", "targets": ["nobody"]]), .fail("No fixtures matched the targets"))
        XCTAssertTrue(MCPRunEffectTool.call(e, ["action": "spin", "id": "x", "targets": ["washes"]]).isError)
    }
}
