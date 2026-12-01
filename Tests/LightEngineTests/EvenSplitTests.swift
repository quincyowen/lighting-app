import XCTest
@testable import LightEngine

final class EvenSplitTests: XCTestCase {
    func testSizes() {
        XCTAssertEqual(EvenSplit.sizes(total: 10, parts: 3), [4, 3, 3])
        XCTAssertEqual(EvenSplit.sizes(total: 2, parts: 4), [1, 1, 0, 0])
        XCTAssertEqual(EvenSplit.sizes(total: 5, parts: 0), [])
        XCTAssertEqual(EvenSplit.sizes(total: -3, parts: 2), [0, 0])
    }

    func testSplit() {
        XCTAssertEqual(EvenSplit.split(["a", "b", "c", "d", "e"], parts: 2), [["a", "b", "c"], ["d", "e"]])
        XCTAssertEqual(EvenSplit.split(["a"], parts: 3), [["a"], [], []])
    }
}
