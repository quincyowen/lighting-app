import XCTest
@testable import LightEngine

final class CueLoopTests: XCTestCase {
    func testSimpleLoop() {
        XCTAssertEqual(CueLoop.sequence(count: 5, loops: [2: [1, 2]], limit: 100), [0, 1, 2, 1, 2, 1, 2, 3, 4])
        XCTAssertEqual(CueLoop.sequence(count: 3, loops: [:], limit: 100), [0, 1, 2])
    }

    func testNestedLoopsResetInner() {
        XCTAssertEqual(CueLoop.sequence(count: 4, loops: [1: [1, 1], 2: [0, 1]], limit: 100), [0, 1, 1, 2, 0, 1, 1, 2, 3])
    }

    func testInvalidAndLimit() {
        XCTAssertEqual(CueLoop.sequence(count: 2, loops: [0: [3, 5]], limit: 100), [0, 1])
        XCTAssertEqual(CueLoop.sequence(count: 3, loops: [2: [0, 0]], limit: 100), [0, 1, 2])
        XCTAssertEqual(CueLoop.sequence(count: 3, loops: [2: [0, 100]], limit: 7), [0, 1, 2, 0, 1, 2, 0])
        XCTAssertEqual(CueLoop.sequence(count: 3, loops: [:], limit: 0), [])
    }
}
