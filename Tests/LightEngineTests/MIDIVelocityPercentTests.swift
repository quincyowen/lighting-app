import XCTest
@testable import LightEngine

final class MIDIVelocityPercentTests: XCTestCase {
    func testPercent() {
        XCTAssertEqual(MIDIVelocityPercent.percent(127), 100)
        XCTAssertEqual(MIDIVelocityPercent.percent(64), 50)
        XCTAssertEqual(MIDIVelocityPercent.percent(1), 1)
        XCTAssertEqual(MIDIVelocityPercent.percent(0), 0)
    }

    func testClamped() {
        XCTAssertEqual(MIDIVelocityPercent.percent(200), 100)
        XCTAssertEqual(MIDIVelocityPercent.percent(-4), 0)
    }
}
