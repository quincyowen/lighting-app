import XCTest
@testable import LightEngine

final class LayoutNudgeTests: XCTestCase {
    private func eq(_ p: (x: Double, y: Double), _ x: Double, _ y: Double, line: UInt = #line) {
        XCTAssertEqual(p.x, x, accuracy: 1e-9, line: line); XCTAssertEqual(p.y, y, accuracy: 1e-9, line: line)
    }

    func testNudge() {
        eq(LayoutNudge.nudge(x: 10, y: 5, direction: .right, shift: false), 11, 5)
        eq(LayoutNudge.nudge(x: 10, y: 5, direction: .up, shift: false), 10, 4)
        eq(LayoutNudge.nudge(x: 10, y: 5, direction: .right, shift: true), 16, 5)
        eq(LayoutNudge.nudge(x: 16, y: 5, direction: .right, shift: true), 24, 5)
        eq(LayoutNudge.nudge(x: 10, y: 5, direction: .left, shift: true), 8, 5)
        eq(LayoutNudge.nudge(x: 16, y: 5, direction: .left, shift: true), 8, 5)
        eq(LayoutNudge.nudge(x: 10, y: 0, direction: .up, shift: true), 10, -8)
        eq(LayoutNudge.nudge(x: 10, y: 5, direction: .down, shift: true, grid: 0), 10, 6)
    }

    func testClamped() {
        eq(LayoutNudge.clamped(x: -4, y: 300, width: 80, height: 40, boardWidth: 400, boardHeight: 300), 0, 260)
        eq(LayoutNudge.clamped(x: 50, y: 50, width: 500, height: 40, boardWidth: 400, boardHeight: 300), 0, 50)
    }
}
