import XCTest
@testable import LightEngine

final class MoveInBlackTests: XCTestCase {
    func testPrepositionIDs() {
        let fixtures = [
            MIBFixture(id: "spot2", currentDimmer: 0, nextDimmer: 0.8, darkSince: 1),
            MIBFixture(id: "spot1", currentDimmer: 0, nextDimmer: 1, darkSince: 0),
            MIBFixture(id: "lit", currentDimmer: 0.5, nextDimmer: 1, darkSince: nil),
            MIBFixture(id: "staysDark", currentDimmer: 0, nextDimmer: 0, darkSince: 0),
            MIBFixture(id: "justDark", currentDimmer: 0, nextDimmer: 1, darkSince: 9.5),
        ]
        XCTAssertEqual(MoveInBlack.prepositionIDs(fixtures, now: 10, delay: 1), ["spot1", "spot2"])
        XCTAssertEqual(MoveInBlack.prepositionIDs(fixtures, now: 10, delay: 0.5), ["justDark", "spot1", "spot2"])
        XCTAssertEqual(MoveInBlack.prepositionIDs([], now: 10, delay: 1), [])
    }

    func testEarlyStart() {
        XCTAssertEqual(MoveInBlack.earlyStart(goTime: 10, moveTime: 3, darkSince: 2), 7)
        XCTAssertEqual(MoveInBlack.earlyStart(goTime: 10, moveTime: 3, darkSince: 7), 7)
        XCTAssertNil(MoveInBlack.earlyStart(goTime: 10, moveTime: 3, darkSince: 8))
    }
}