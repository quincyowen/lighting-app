import XCTest
@testable import LightEngine

final class MCPPaletteLookTests: XCTestCase {
    func testColorsAndAssign() {
        XCTAssertEqual(PaletteLook.colors(["#ff0000", "nope", "f00", "#00ff00"]), [[255, 0, 0], [0, 255, 0]])
        let rg = [[255, 0, 0], [0, 255, 0]]
        XCTAssertEqual(PaletteLook.assign(count: 3, colors: rg, mode: "alternate"), [[255, 0, 0], [0, 255, 0], [255, 0, 0]])
        XCTAssertEqual(PaletteLook.assign(count: 4, colors: rg, mode: "blocks"), [[255, 0, 0], [255, 0, 0], [0, 255, 0], [0, 255, 0]])
        XCTAssertEqual(PaletteLook.assign(count: 3, colors: [[1, 2, 3], [4, 5, 6], [7, 8, 9]], mode: "blocks").count, 3)
        XCTAssertEqual(PaletteLook.assign(count: 0, colors: rg, mode: "blocks"), [])
        XCTAssertEqual(PaletteLook.assign(count: 2, colors: [], mode: "alternate"), [])
    }

    func testApplyAndTool() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(MCPPaletteLookTool.call(e, ["colors": ["#204060", "#c08040"], "targets": ["stage", "hz"]]),
                       .ok("Palette look on 4 fixtures: w1=#204060, w2=#C08040, m1=#204060, m2=#C08040"))
        XCTAssertEqual(MCPRig.level(e, "w2", "red")!, 192.0 / 255, accuracy: 1e-9)
        XCTAssertEqual(MCPRig.level(e, "w2", "white"), 0)
        XCTAssertEqual(e.applyPalette(["#111111", "#222222"], targets: ["stage"], mode: "blocks"), ["w1=#111111", "w2=#111111", "m1=#222222", "m2=#222222"])
        XCTAssertEqual(MCPPaletteLookTool.call(e, ["colors": ["nope"], "targets": ["stage"]]), .fail("No valid hex colors"))
        XCTAssertEqual(MCPPaletteLookTool.call(e, ["colors": ["#fff"], "targets": ["hz"]]), .fail("No color fixtures in the targets"))
        XCTAssertTrue(MCPPaletteLookTool.call(e, ["colors": ["#fff"], "targets": ["w1"], "mode": "random"]).isError)
    }
}
