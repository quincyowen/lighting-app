import XCTest
@testable import LightEngine

final class MCPGetDMXTests: XCTestCase {
    func testRangeReadsPatchedChannels() throws {
        let e = try MCPRig.engine()
        e.time = 0
        e.trySetProgrammer(fixture: "w1", attribute: "dimmer", value: 1)
        e.trySetProgrammer(fixture: "w1", attribute: "red", value: 1)
        e.trySetProgrammer(fixture: "w1", attribute: "green", value: 0.2)
        e.setProgrammerEnabled(true)
        e.tick()
        XCTAssertEqual(e.dmxRange(universe: 1, start: 1, count: 4), [255, 255, 51, 0])
        XCTAssertEqual(e.dmxRange(universe: 1, start: 511, count: 10).count, 2)
        XCTAssertEqual(e.dmxRange(universe: 1, start: 0, count: 2), e.dmxRange(universe: 1, start: 1, count: 2))
        XCTAssertEqual(e.dmxRange(universe: 1, start: 5, count: 0), [])
        XCTAssertEqual(e.dmxRange(universe: 9, start: 1, count: 3), [0, 0, 0])
    }

    func testTool() throws {
        let e = try MCPRig.engine()
        e.time = 0
        e.trySetProgrammer(fixture: "w1", attribute: "dimmer", value: 1)
        e.setProgrammerEnabled(true)
        e.tick()
        XCTAssertEqual(MCPGetDMXTool.call(e, ["start": 1, "count": 3]), .ok("U1 1-3: 255 0 0"))
        XCTAssertEqual(MCPGetDMXTool.call(e, [:]).text.hasPrefix("U1 1-16: 255 0 0"), true)
        XCTAssertEqual(MCPGetDMXTool.call(e, ["universe": 2, "start": 10, "count": 2]), .ok("U2 10-11: 0 0"))
        XCTAssertEqual(MCPGetDMXTool.call(e, ["start": 512, "count": 5]), .ok("U1 512-512: 0"))
        XCTAssertTrue(MCPGetDMXTool.call(e, ["count": 100]).isError)
        XCTAssertTrue(MCPGetDMXTool.call(e, ["start": 0]).isError)
    }
}
