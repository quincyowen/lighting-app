import XCTest
@testable import LightEngine

final class LevelDeltaParseTests: XCTestCase {
    func testAbsoluteAndWords() {
        XCTAssertEqual(LevelDeltaParse.apply("50", to: 20), 50)
        XCTAssertEqual(LevelDeltaParse.apply("full", to: 3), 100)
        XCTAssertEqual(LevelDeltaParse.apply("Out", to: 70), 0)
        XCTAssertEqual(LevelDeltaParse.apply("75%", to: 0), 75)
        XCTAssertEqual(LevelDeltaParse.apply("150", to: 0), 100)
    }

    func testRelativeAndRejects() {
        XCTAssertEqual(LevelDeltaParse.apply("+10", to: 20), 30)
        XCTAssertEqual(LevelDeltaParse.apply("-5", to: 20), 15)
        XCTAssertEqual(LevelDeltaParse.apply("-50", to: 20), 0)
        XCTAssertEqual(LevelDeltaParse.apply("++", to: 95), 100)
        XCTAssertEqual(LevelDeltaParse.apply("--", to: 40), 30)
        XCTAssertNil(LevelDeltaParse.apply("abc", to: 1))
        XCTAssertNil(LevelDeltaParse.apply("+", to: 1))
        XCTAssertNil(LevelDeltaParse.apply("", to: 1))
    }
}
