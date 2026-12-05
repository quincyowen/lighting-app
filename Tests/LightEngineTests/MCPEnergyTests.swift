import XCTest
@testable import LightEngine

final class MCPEnergyTests: XCTestCase {
    func testLevelsAndScale() {
        XCTAssertEqual(EnergyScale.unit(0), 0, accuracy: 1e-12)
        XCTAssertEqual(EnergyScale.unit(0.8), 0.8, accuracy: 1e-12)
        XCTAssertEqual(EnergyScale.unit(1), 1, accuracy: 1e-12)
        XCTAssertEqual(EnergyScale.unit(8), 0.8, accuracy: 1e-12)
        XCTAssertEqual(EnergyScale.unit(10), 1, accuracy: 1e-12)
        XCTAssertEqual(EnergyScale.unit(-2), 0, accuracy: 1e-12)
        XCTAssertEqual(EnergyScale.levels(0), EnergyLevels(intensity: 0.35, effectSpeedHz: 0.05, movementSize: 0.1, goboSpin: 0.05))
        let top = EnergyScale.levels(2)
        XCTAssertEqual(top.intensity, 1, accuracy: 1e-9)
        XCTAssertEqual(top.effectSpeedHz, 0.5, accuracy: 1e-9)
        XCTAssertEqual(top.movementSize, 0.6, accuracy: 1e-9)
        XCTAssertEqual(top.goboSpin, 0.3, accuracy: 1e-9)
        let move = EnergyScale.scale(CueEffect(id: "m", kind: .moveCircle, speedHz: 2, size: 1), energy: 0.5)
        XCTAssertEqual(move.speedHz, 0.275, accuracy: 1e-9)
        XCTAssertEqual(move.size, 0.35, accuracy: 1e-9)
        let dim = EnergyScale.scale(CueEffect(id: "d", kind: .dimmerSine, speedHz: 2, size: 0.8), energy: 0.5)
        XCTAssertEqual(dim.size, 0.8, accuracy: 1e-9)
        XCTAssertEqual(dim.speedHz, 0.275, accuracy: 1e-9)
    }

    func testApplyAndTool() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(MCPEnergyTool.call(e, ["energy": 0.8, "targets": ["movers"]]),
                       .ok("Energy 0.80: intensity 87%, speed 0.41 Hz, movement 0.50, gobo spin 0.25 on m1, m2"))
        XCTAssertEqual(MCPRig.level(e, "m1", "dimmer")!, 0.87, accuracy: 1e-9)
        XCTAssertEqual(MCPRig.level(e, "m2", "gobo_rotation")!, 0.25, accuracy: 1e-9)
        XCTAssertEqual(e.applyEnergy(0, targets: ["washes"]), ["w1", "w2"])
        XCTAssertEqual(MCPRig.level(e, "w1", "dimmer")!, 0.35, accuracy: 1e-9)
        XCTAssertNil(MCPRig.level(e, "w1", "gobo_rotation"))
        XCTAssertEqual(MCPEnergyTool.call(e, ["energy": 0.5, "targets": ["x"]]), .fail("No dimmer or gobo spin on: x"))
        XCTAssertEqual(MCPEnergyTool.call(e, ["targets": ["x"]]), .fail("missing energy"))
    }

    func testSongEnergyMarkMatchesTheFraction() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(MCPEnergyTool.call(e, ["energy": 8, "targets": ["movers"]]),
                       .ok("Energy 8/10: intensity 87%, speed 0.41 Hz, movement 0.50, gobo spin 0.25 on m1, m2"))
        XCTAssertEqual(MCPRig.level(e, "m1", "dimmer")!, 0.87, accuracy: 1e-9)
        XCTAssertTrue(MCPEnergyTool.call(e, ["energy": 11, "targets": ["w1"]]).isError)
    }
}
