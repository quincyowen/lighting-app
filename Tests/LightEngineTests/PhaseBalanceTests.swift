import XCTest
@testable import LightEngine

final class PhaseBalanceTests: XCTestCase {
    private let loads: [String: Double] = ["a": 1000, "b": 800, "d": 600, "c": 600, "e": 200]

    func testGreedyAssignment() {
        let a = PhaseBalance.assign(loads, phases: 3)
        XCTAssertEqual(a, ["a": 0, "b": 1, "c": 2, "d": 2, "e": 1])
        XCTAssertEqual(PhaseBalance.totals(loads, assignment: a, phases: 3), [1000, 1000, 1200])
    }

    func testSinglePhaseAndEdges() {
        let a = PhaseBalance.assign(loads, phases: 1)
        XCTAssertEqual(Set(a.values), [0])
        XCTAssertEqual(PhaseBalance.totals(loads, assignment: a, phases: 1), [3200])
        XCTAssertEqual(PhaseBalance.assign(loads, phases: 0), [:])
        XCTAssertEqual(PhaseBalance.totals(loads, assignment: ["a": 5, "b": 0], phases: 2), [800, 0])
    }
}
