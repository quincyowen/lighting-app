import XCTest
@testable import LightEngine

final class MIDISPPBeatsTests: XCTestCase {
    func testBeats() {
        XCTAssertEqual(MIDISPPBeats.beats(0), 0)
        XCTAssertEqual(MIDISPPBeats.beats(16), 4)
        XCTAssertEqual(MIDISPPBeats.beats(6), 1.5)
    }

    func testRejects() {
        XCTAssertNil(MIDISPPBeats.beats(-1))
        XCTAssertNil(MIDISPPBeats.beats(16384))
    }
}
