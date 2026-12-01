import XCTest
@testable import LightEngine

final class DimToWarmTests: XCTestCase {
    func testKelvin() {
        XCTAssertEqual(DimToWarm.kelvin(level: 1, warm: 1800, full: 3200, curve: 0.5), 3200, accuracy: 1e-9)
        XCTAssertEqual(DimToWarm.kelvin(level: 0, warm: 1800, full: 3200, curve: 0.5), 1800, accuracy: 1e-9)
        XCTAssertEqual(DimToWarm.kelvin(level: 0.25, warm: 1800, full: 3200, curve: 0.5), 2500, accuracy: 1e-9)
        XCTAssertEqual(DimToWarm.kelvin(level: 0.5, warm: 2000, full: 3000, curve: 0), 2500, accuracy: 1e-9)
        XCTAssertEqual(DimToWarm.kelvin(level: 4, warm: 2000, full: 3000, curve: 2), 3000, accuracy: 1e-9)
    }

    func testLag() {
        XCTAssertEqual(DimToWarm.lag(current: 0, target: 1, dt: 0.1, upTime: 0.1, downTime: 0.3), 1 - exp(-1), accuracy: 1e-12)
        XCTAssertEqual(DimToWarm.lag(current: 1, target: 0, dt: 0.3, upTime: 0.1, downTime: 0.3), exp(-1), accuracy: 1e-12)
        XCTAssertEqual(DimToWarm.lag(current: 0.2, target: 0.9, dt: 0, upTime: 0.1, downTime: 0.3), 0.2)
        XCTAssertEqual(DimToWarm.lag(current: 0.2, target: 0.9, dt: 0.05, upTime: 0, downTime: 0.3), 0.9)
        XCTAssertEqual(DimToWarm.lag(current: 0.5, target: 0.5, dt: 1, upTime: 0.1, downTime: 0.3), 0.5)
    }
}
