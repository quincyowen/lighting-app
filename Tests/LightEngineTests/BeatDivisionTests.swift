import XCTest
@testable import LightEngine

final class BeatDivisionTests: XCTestCase {
    func testBeats() {
        XCTAssertEqual(try XCTUnwrap(BeatDivision.beats("1/4")), 1, accuracy: 1e-12)
        XCTAssertEqual(try XCTUnwrap(BeatDivision.beats("1/8")), 0.5, accuracy: 1e-12)
        XCTAssertEqual(try XCTUnwrap(BeatDivision.beats("1/8T")), 1.0 / 3.0, accuracy: 1e-12)
        XCTAssertEqual(try XCTUnwrap(BeatDivision.beats("1/4.")), 1.5, accuracy: 1e-12)
        XCTAssertEqual(try XCTUnwrap(BeatDivision.beats("2")), 8, accuracy: 1e-12)
        XCTAssertEqual(try XCTUnwrap(BeatDivision.beats("3/4")), 3, accuracy: 1e-12)
        XCTAssertNil(BeatDivision.beats("1/0"))
        XCTAssertNil(BeatDivision.beats("x"))
        XCTAssertNil(BeatDivision.beats(""))
    }

    func testSeconds() {
        XCTAssertEqual(try XCTUnwrap(BeatDivision.seconds("1/4", bpm: 120)), 0.5, accuracy: 1e-12)
        XCTAssertEqual(try XCTUnwrap(BeatDivision.seconds("1/16", bpm: 60)), 0.25, accuracy: 1e-12)
        XCTAssertNil(BeatDivision.seconds("1/4", bpm: 0))
    }
}
