import XCTest
@testable import LightEngine

final class BeatMultiplierTests: XCTestCase {
    func testLabel() {
        XCTAssertEqual(BeatMultiplier.label(0.25), "1/4")
        XCTAssertEqual(BeatMultiplier.label(0.5), "1/2")
        XCTAssertEqual(BeatMultiplier.label(1), "1x")
        XCTAssertEqual(BeatMultiplier.label(4), "4x")
        XCTAssertEqual(BeatMultiplier.label(0), "0")
    }

    func testStep() {
        XCTAssertEqual(BeatMultiplier.step(1, up: true), 2)
        XCTAssertEqual(BeatMultiplier.step(4, up: true), 4)
        XCTAssertEqual(BeatMultiplier.step(0.25, up: false), 0.25)
        XCTAssertEqual(BeatMultiplier.step(0.6, up: false), 0.25)
        XCTAssertEqual(BeatMultiplier.step(3, up: true), 4)
    }
}
