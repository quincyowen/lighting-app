import XCTest
@testable import LightEngine

final class GroupOutlineTests: XCTestCase {
    private func pts(_ v: [[Double]]) -> [OutlinePoint] { v.map { OutlinePoint(x: $0[0], y: $0[1]) } }
    private func xy(_ p: [OutlinePoint]) -> [[Double]] { p.map { [$0.x, $0.y] } }

    func testHull() {
        XCTAssertEqual(xy(GroupOutline.hull(pts([[0, 0], [2, 0], [2, 2], [0, 2], [1, 1], [1, 0]]))), [[0, 0], [2, 0], [2, 2], [0, 2]])
        XCTAssertEqual(xy(GroupOutline.hull(pts([[3, 1], [0, 0], [1, 3], [4, 4], [2, 2], [-1, 2]]))), [[-1, 2], [0, 0], [3, 1], [4, 4], [1, 3]])
        XCTAssertEqual(xy(GroupOutline.hull(pts([[0, 0], [1, 1], [2, 2]]))), [[0, 0], [2, 2]])
        XCTAssertEqual(xy(GroupOutline.hull(pts([[1, 1], [0, 0], [1, 1]]))), [[0, 0], [1, 1]])
        XCTAssertEqual(GroupOutline.hull([]), [])
    }

    func testPadded() {
        let p = GroupOutline.padded(pts([[0, 0], [2, 0], [2, 2], [0, 2], [1, 1]]), margin: 2.0.squareRoot())
        XCTAssertEqual(p.count, 4)
        let want: [[Double]] = [[-1, -1], [3, -1], [3, 3], [-1, 3]]
        for i in 0..<4 {
            XCTAssertEqual(p[i].x, want[i][0], accuracy: 1e-9)
            XCTAssertEqual(p[i].y, want[i][1], accuracy: 1e-9)
        }
        XCTAssertEqual(xy(GroupOutline.padded(pts([[5, 5]]), margin: 1)), [[5, 5]])
        XCTAssertEqual(GroupOutline.padded([], margin: 1), [])
    }
}
