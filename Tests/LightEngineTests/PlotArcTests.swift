import XCTest
@testable import LightEngine

final class PlotArcTests: XCTestCase {
    private func close(_ a: [[Double]], _ b: [[Double]], file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(a.count, b.count, file: file, line: line)
        for (p, q) in zip(a, b) {
            XCTAssertEqual(p[0], q[0], accuracy: 1e-9, file: file, line: line)
            XCTAssertEqual(p[1], q[1], accuracy: 1e-9, file: file, line: line)
        }
    }

    func testArc() {
        close(PlotArc.points(count: 3, cx: 10, cy: 20, radius: 5, startDegrees: 0, endDegrees: 90),
              [[15, 20], [13.535533905932738, 23.535533905932738], [10, 25]])
        close(PlotArc.points(count: 1, cx: 0, cy: 0, radius: 2, startDegrees: 0, endDegrees: 180), [[0, 2]])
        close(PlotArc.points(count: 0, cx: 0, cy: 0, radius: 2, startDegrees: 0, endDegrees: 180), [])
    }

    func testLine() {
        close(PlotArc.line(count: 3, x1: 0, y1: 0, x2: 10, y2: 0), [[0, 0], [5, 0], [10, 0]])
        close(PlotArc.line(count: 2, x1: 0, y1: 0, x2: 10, y2: 20, margin: 0.1), [[1, 2], [9, 18]])
        close(PlotArc.line(count: 1, x1: 0, y1: 0, x2: 10, y2: 0, margin: 0.3), [[5, 0]])
        close(PlotArc.line(count: 2, x1: 0, y1: 0, x2: 100, y2: 0, margin: 0.9), [[49, 0], [51, 0]])
    }
}
