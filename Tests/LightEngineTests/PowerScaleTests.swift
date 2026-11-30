import XCTest
@testable import LightEngine

final class PowerScaleTests: XCTestCase {
    private let watts: [String: Double] = ["wash1": 400, "wash2": 400, "spot": 800]

    func testDrawAndFactor() {
        let levels: [String: Double] = ["wash1": 1, "wash2": 0.5, "spot": 1, "par": 1]
        XCTAssertEqual(PowerScale.draw(watts: watts, levels: levels), 1400, accuracy: 1e-9)
        XCTAssertEqual(PowerScale.factor(watts: watts, levels: levels, budget: 2000), 1)
        XCTAssertEqual(PowerScale.factor(watts: watts, levels: levels, budget: 700), 0.5, accuracy: 1e-9)
        XCTAssertEqual(PowerScale.factor(watts: watts, levels: levels, budget: 0), 0)
    }

    func testScaled() {
        let out = PowerScale.scaled(watts: watts, levels: ["wash1": 2, "spot": 1], budget: 600)
        XCTAssertEqual(out["wash1"]!, 0.5, accuracy: 1e-9)
        XCTAssertEqual(out["spot"]!, 0.5, accuracy: 1e-9)
        XCTAssertEqual(PowerScale.scaled(watts: watts, levels: [:], budget: 10), [:])
    }
}
