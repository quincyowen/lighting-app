import XCTest
@testable import LightEngine

final class StrokeSmootherTests: XCTestCase {
    private func close(_ a: [[Double]], _ b: [[Double]], file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(a.count, b.count, file: file, line: line)
        for (p, q) in zip(a, b) {
            XCTAssertEqual(p[0], q[0], accuracy: 1e-9, file: file, line: line)
            XCTAssertEqual(p[1], q[1], accuracy: 1e-9, file: file, line: line)
        }
    }

    func testSpacing() {
        var s = StrokeSmoother(smoothing: 0, spacing: 0.025)
        close(s.add(x: 0, y: 0), [[0, 0]])
        close(s.add(x: 0.1, y: 0), [[0.025, 0], [0.05, 0], [0.075, 0], [0.1, 0]])
        close(s.add(x: 0.11, y: 0), [])
        close(s.add(x: 0.13, y: 0), [[0.125, 0]])
        s.end()
        close(s.add(x: 0.5, y: 0.5), [[0.5, 0.5]])
    }

    func testSmoothing() {
        var s = StrokeSmoother(smoothing: 0.5, spacing: 0)
        close(s.add(x: 0, y: 0), [[0, 0]])
        close(s.add(x: 1, y: 0), [[0.5, 0]])
        close(s.add(x: 1, y: 1), [[0.75, 0.5]])
        var t = StrokeSmoother(smoothing: 0.5, spacing: 0.1)
        _ = t.add(x: 0, y: 0)
        close(t.add(x: 0.6, y: 0.8), [[0.06, 0.08], [0.12, 0.16], [0.18, 0.24], [0.24, 0.32], [0.3, 0.4]])
    }
}
