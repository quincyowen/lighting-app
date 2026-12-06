import XCTest
@testable import LightEngine

final class TapTempoRunTests: XCTestCase {
func testSteadyTaps() throws {
        XCTAssertEqual(try XCTUnwrap(TapTempoRun.bpm(taps: [0, 0.5, 1.0, 1.5], maxTaps: 8)), 120, accuracy: 1e-9)
        XCTAssertEqual(try XCTUnwrap(TapTempoRun.bpm(taps: [10, 10.6], maxTaps: 8)), 100, accuracy: 1e-9)
    }

    func testNewRunAndLimits() throws {
        XCTAssertEqual(try XCTUnwrap(TapTempoRun.bpm(taps: [0, 0.5, 5, 5.5, 6], maxTaps: 8)), 120, accuracy: 1e-9)
        XCTAssertEqual(try XCTUnwrap(TapTempoRun.bpm(taps: [0, 1, 1.5, 2, 2.5], maxTaps: 3)), 120, accuracy: 1e-9)
        XCTAssertNil(TapTempoRun.bpm(taps: [0], maxTaps: 8))
        XCTAssertNil(TapTempoRun.bpm(taps: [0, 3], maxTaps: 8))
        XCTAssertNil(TapTempoRun.bpm(taps: [], maxTaps: 8))
        XCTAssertNil(TapTempoRun.bpm(taps: [1, 1], maxTaps: 8))
    }
}
