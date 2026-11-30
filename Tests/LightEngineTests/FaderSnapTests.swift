import XCTest
@testable import LightEngine

final class FaderSnapTests: XCTestCase {
    func testSnapped() {
        XCTAssertEqual(FaderSnap.snapped(base: "open", cue: "gobo 3", level: 0.49), "open")
        XCTAssertEqual(FaderSnap.snapped(base: "open", cue: "gobo 3", level: 0.5), "gobo 3")
        XCTAssertEqual(FaderSnap.snapped(base: 2, cue: 7, level: 1), 7)
    }

    func testFaded() {
        XCTAssertEqual(FaderSnap.faded(base: 0.2, cue: 1, level: 0.5), 0.6, accuracy: 1e-12)
        XCTAssertEqual(FaderSnap.faded(base: 0.8, cue: 0, level: 0.25), 0.6, accuracy: 1e-12)
        XCTAssertEqual(FaderSnap.faded(base: 0.2, cue: 1, level: 3), 1, accuracy: 1e-12)
        XCTAssertEqual(FaderSnap.faded(base: 0.2, cue: 1, level: -1), 0.2, accuracy: 1e-12)
    }

    func testCrosses() {
        XCTAssertTrue(FaderSnap.crossesSnap(from: 0.4, to: 0.5))
        XCTAssertTrue(FaderSnap.crossesSnap(from: 0.9, to: 0.1))
        XCTAssertFalse(FaderSnap.crossesSnap(from: 0.5, to: 1))
        XCTAssertFalse(FaderSnap.crossesSnap(from: 0, to: 0.49))
    }
}
