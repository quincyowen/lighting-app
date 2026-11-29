import XCTest
@testable import LightEngine

final class PulseWaveTests: XCTestCase {
    func testLevel() {
        XCTAssertEqual(PulseWave.level(phase: 0.05, rise: 0.1, hold: 0.2, fall: 0.1), 0.5, accuracy: 1e-9)
        XCTAssertEqual(PulseWave.level(phase: 0.2, rise: 0.1, hold: 0.2, fall: 0.1), 1, accuracy: 1e-9)
        XCTAssertEqual(PulseWave.level(phase: 0.35, rise: 0.1, hold: 0.2, fall: 0.1), 0.5, accuracy: 1e-9)
        XCTAssertEqual(PulseWave.level(phase: 0.5, rise: 0.1, hold: 0.2, fall: 0.1), 0, accuracy: 1e-9)
        XCTAssertEqual(PulseWave.level(phase: -0.95, rise: 0.1, hold: 0.2, fall: 0.1), 0.5, accuracy: 1e-9)
        XCTAssertEqual(PulseWave.level(phase: 0, rise: 0, hold: 0.5, fall: 0), 1, accuracy: 1e-9)
    }

    func testScaledAndPhase() {
        XCTAssertEqual(PulseWave.level(phase: 0.125, rise: 0.5, hold: 0.5, fall: 1), 0.5, accuracy: 1e-9)
        XCTAssertEqual(PulseWave.level(phase: 0.75, rise: 0.5, hold: 0.5, fall: 1), 0.5, accuracy: 1e-9)
        XCTAssertEqual(PulseWave.phase(time: 1.25, rate: 2), 0.5, accuracy: 1e-9)
        XCTAssertEqual(PulseWave.phase(time: 3, rate: 0), 0, accuracy: 1e-9)
    }
}
