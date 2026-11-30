import XCTest
@testable import LightEngine

final class PhaseContinuityTests: XCTestCase {
    func testPhase() {
        XCTAssertEqual(PhaseContinuity.phase(time: 10, hz: 1, offset: 0.25), 0.25, accuracy: 1e-9)
        XCTAssertEqual(PhaseContinuity.phase(time: 1, hz: 0.5, offset: -0.75), 0.75, accuracy: 1e-9)
    }

    func testRetime() {
        XCTAssertEqual(PhaseContinuity.retime(time: 10, oldHz: 1, oldOffset: 0.25, newHz: 2), 0.25, accuracy: 1e-9)
        let o = PhaseContinuity.retime(time: 10.3, oldHz: 1, oldOffset: 0, newHz: 0.5)
        XCTAssertEqual(o, 0.15, accuracy: 1e-9)
        XCTAssertEqual(PhaseContinuity.phase(time: 10.3, hz: 0.5, offset: o), 0.3, accuracy: 1e-9)
        XCTAssertEqual(PhaseContinuity.retime(time: 2, oldHz: 0, oldOffset: 0.4, newHz: 0), 0.4, accuracy: 1e-9)
    }
}
