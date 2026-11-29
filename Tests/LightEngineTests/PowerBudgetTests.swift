import XCTest
@testable import LightEngine

final class PowerBudgetTests: XCTestCase {
    func testCircuits() {
        let c = PowerBudget.circuits([
            .init(circuit: "B2", watts: 600, count: 3),
            .init(circuit: " A1 ", watts: 150, count: 4),
            .init(circuit: "A1", watts: 240),
            .init(circuit: "", watts: 100, count: -2),
        ])
        XCTAssertEqual(c.map(\.name), ["A1", "B2", "Unassigned"])
        XCTAssertEqual(c[0], .init(name: "A1", watts: 840, amps: 7, percent: 35, over: false))
        XCTAssertEqual(c[1], .init(name: "B2", watts: 1800, amps: 15, percent: 75, over: false))
        XCTAssertEqual(c[2].watts, 0)
        XCTAssertEqual(PowerBudget.circuits([.init(circuit: "x", watts: 1)], volts: 0), [])
    }

    func testWarnings() {
        let c = PowerBudget.circuits([.init(circuit: "Stage", watts: 2040), .init(circuit: "FOH", watts: 1920)])
        XCTAssertEqual(c.map(\.over), [false, true])
        XCTAssertEqual(PowerBudget.warnings(c), ["Stage: 17 A is over the continuous limit"])
        let eu = PowerBudget.circuits([.init(circuit: "EU", watts: 2500)], volts: 230, breakerAmps: 16)
        XCTAssertEqual(eu[0].amps, 2500.0 / 230, accuracy: 1e-9)
        XCTAssertFalse(eu[0].over)
    }
}
