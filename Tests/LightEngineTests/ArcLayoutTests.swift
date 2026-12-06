import XCTest
@testable import LightEngine

final class ArcLayoutTests: XCTestCase {
    private func check(_ got: [ArcPoint], _ want: [(Double, Double)], file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(got.count, want.count, file: file, line: line)
        for (g, w) in zip(got, want) {
            XCTAssertEqual(g.x, w.0, accuracy: 1e-9, file: file, line: line)
            XCTAssertEqual(g.y, w.1, accuracy: 1e-9, file: file, line: line)
        }
    }

    func testCircleAndArc() {
        check(ArcLayout.points(count: 4, radius: 1, startDegrees: 0, spanDegrees: 360), [(1, 0), (0, 1), (-1, 0), (0, -1)])
        check(ArcLayout.points(count: 3, radius: 2, startDegrees: 0, spanDegrees: 180), [(2, 0), (0, 2), (-2, 0)])
    }

    func testEdges() {
        check(ArcLayout.points(count: 1, radius: 3, startDegrees: 90, spanDegrees: 180), [(0, 3)])
        XCTAssertEqual(ArcLayout.points(count: 0, radius: 1, startDegrees: 0, spanDegrees: 90), [])
        check(ArcLayout.points(count: 2, radius: 1, startDegrees: 0, spanDegrees: -90), [(1, 0), (0, -1)])
    }
}
