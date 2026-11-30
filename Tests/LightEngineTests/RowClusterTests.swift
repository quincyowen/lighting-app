import XCTest
@testable import LightEngine

final class RowClusterTests: XCTestCase {
    private let pts: [String: [Double]] = ["A": [0, 0], "B": [2, 0.1], "C": [1, 0.05], "D": [0, 1], "E": [3, 1.2], "F": [1, 5], "bad": [1]]

    func testRows() {
        XCTAssertEqual(RowCluster.rows(pts, tolerance: 0.3), [["A", "C", "B"], ["D", "E"], ["F"]])
        XCTAssertEqual(RowCluster.rows(pts, tolerance: 0), [["A"], ["C"], ["B"], ["D"], ["E"], ["F"]])
        XCTAssertEqual(RowCluster.rows(pts, tolerance: 10), [["A", "D", "C", "F", "B", "E"]])
    }

    func testStartYIsTheRowAnchor() {
        let chain: [String: [Double]] = ["p": [0, 0], "q": [1, 0.2], "r": [2, 0.4]]
        XCTAssertEqual(RowCluster.rows(chain, tolerance: 0.25), [["p", "q"], ["r"]])
        XCTAssertEqual(RowCluster.rows([:], tolerance: 1), [])
    }
}
