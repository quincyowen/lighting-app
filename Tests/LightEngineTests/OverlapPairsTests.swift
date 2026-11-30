import XCTest
@testable import LightEngine

final class OverlapPairsTests: XCTestCase {
    func testPairs() {
        let pts: [String: [Double]] = ["c": [0.3, 0], "a": [0, 0], "b": [0.4, 0.3], "d": [5, 5], "e": [1]]
        XCTAssertEqual(OverlapPairs.pairs(pts, minDistance: 0.5), [["a", "c"], ["b", "c"]])
        XCTAssertEqual(OverlapPairs.pairs(pts, minDistance: 0.3), [])
        XCTAssertEqual(OverlapPairs.pairs(pts, minDistance: 0.31), [["a", "c"]])
        XCTAssertEqual(OverlapPairs.pairs([:], minDistance: 1), [])
    }
}
