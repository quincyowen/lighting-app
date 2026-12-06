import XCTest
@testable import LightEngine

final class FixtureCountTextTests: XCTestCase {
func testSingularAndPlural() {
        XCTAssertEqual(FixtureCountText.text(1, noun: "fixture"), "1 fixture")
        XCTAssertEqual(FixtureCountText.text(3, noun: "fixture"), "3 fixtures")
        XCTAssertEqual(FixtureCountText.text(0, noun: "preset"), "0 presets")
    }

    func testNegativeClamps() {
        XCTAssertEqual(FixtureCountText.text(-2, noun: "cue"), "0 cues")
    }
}
