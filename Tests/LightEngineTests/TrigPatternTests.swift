import XCTest
@testable import LightEngine

final class TrigPatternTests: XCTestCase {
    func testSteps() {
        XCTAssertEqual(TrigPattern.steps("x..X | .x-o"), [true, false, false, true, false, true, false, false])
        XCTAssertEqual(TrigPattern.steps(""), [])
        XCTAssertEqual(TrigPattern.stepTime(3, swing: 0), 0.75)
        XCTAssertEqual(TrigPattern.stepTime(3, swing: 1), 0.875)
        XCTAssertEqual(TrigPattern.stepTime(2, swing: 1), 0.5)
        XCTAssertEqual(TrigPattern.stepTime(1, swing: 5), 0.375)
    }

    func testHits() {
        let four = "x...x...x...x..."
        XCTAssertEqual(TrigPattern.hits(four, from: 0, to: 4, swing: 0), [0, 4, 8, 12])
        XCTAssertEqual(TrigPattern.hits(four, from: 0, to: 8, swing: 0), [0, 4, 8, 12, 0, 4, 8, 12])
        XCTAssertEqual(TrigPattern.hits(four, from: 3.5, to: 4.5, swing: 0), [0])
        XCTAssertEqual(TrigPattern.hits("xx", from: 0, to: 0.5, swing: 1), [0, 1])
        XCTAssertEqual(TrigPattern.hits("xx", from: 0.3, to: 0.4, swing: 1), [1])
        XCTAssertEqual(TrigPattern.hits(".x", from: 0, to: 1, swing: 0), [1, 1])
        XCTAssertEqual(TrigPattern.hits("x", from: -0.5, to: 0.1, swing: 0), [0, 0, 0])
        XCTAssertEqual(TrigPattern.hits("....", from: 0, to: 4, swing: 0), [])
        XCTAssertEqual(TrigPattern.hits(four, from: 2, to: 2, swing: 0), [])
    }
}
