import XCTest
@testable import LightEngine

final class DimmerLimitTests: XCTestCase {
    func testModes() {
        XCTAssertEqual(DimmerLimit.scaled(0.5, limit: 0.8), 0.4, accuracy: 1e-12)
        XCTAssertEqual(DimmerLimit.clipped(0.9, limit: 0.8), 0.8, accuracy: 1e-12)
        XCTAssertEqual(DimmerLimit.clipped(0.5, limit: 0.8), 0.5, accuracy: 1e-12)
        XCTAssertEqual(DimmerLimit.scaled(2, limit: 1.5), 1, accuracy: 1e-12)
        XCTAssertEqual(DimmerLimit.scaled(0.5, limit: -1), 0, accuracy: 1e-12)
    }

    func testEffective() {
        let groups = ["Front": ["Wash 1", "Wash 2"], "All": ["Wash 1", "Wash 2", "Spot 1"]]
        let gl = ["Front": 0.7]
        XCTAssertEqual(DimmerLimit.effectiveLimit(fixture: "Wash 1", own: ["Wash 1": 0.9], groups: groups, groupLimits: gl), 0.7, accuracy: 1e-12)
        XCTAssertEqual(DimmerLimit.effectiveLimit(fixture: "Wash 2", own: ["Wash 2": 0.5], groups: groups, groupLimits: gl), 0.5, accuracy: 1e-12)
        XCTAssertEqual(DimmerLimit.effectiveLimit(fixture: "Spot 1", own: [:], groups: groups, groupLimits: gl), 1, accuracy: 1e-12)
        XCTAssertEqual(DimmerLimit.effectiveLimit(fixture: "Haze", own: ["Haze": 3], groups: [:], groupLimits: [:]), 1, accuracy: 1e-12)
    }
}
