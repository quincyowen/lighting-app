import XCTest
@testable import LightEngine

final class FanMathTests: XCTestCase {
    private func check(_ got: [Double], _ want: [Double], file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(got.count, want.count, "count", file: file, line: line)
        for (g, w) in zip(got, want) { XCTAssertEqual(g, w, accuracy: 1e-9, file: file, line: line) }
    }

    func testLinear() {
        check(FanMath.values(count: 3, start: 0, end: 1, shape: .linear), [0, 0.5, 1])
        check(FanMath.values(count: 4, start: 0, end: 1, shape: .linear), [0, 1.0 / 3, 2.0 / 3, 1])
        check(FanMath.values(count: 5, start: 0, end: 1, shape: .linear), [0, 0.25, 0.5, 0.75, 1])
        check(FanMath.values(count: 3, start: 0.2, end: 0.8, shape: .linear), [0.2, 0.5, 0.8])
        check(FanMath.values(count: 3, start: 1, end: 0, shape: .linear), [1, 0.5, 0])
    }

    func testFromCenter() {
        check(FanMath.values(count: 3, start: 0, end: 1, shape: .fromCenter), [1, 0, 1])
        check(FanMath.values(count: 4, start: 0, end: 1, shape: .fromCenter), [1, 1.0 / 3, 1.0 / 3, 1])
        check(FanMath.values(count: 5, start: 0, end: 1, shape: .fromCenter), [1, 0.5, 0, 0.5, 1])
        check(FanMath.values(count: 3, start: 0.2, end: 0.8, shape: .fromCenter), [0.8, 0.2, 0.8])
        check(FanMath.values(count: 2, start: 0, end: 1, shape: .fromCenter), [1, 1])
    }

    func testToCenter() {
        check(FanMath.values(count: 3, start: 0, end: 1, shape: .toCenter), [0, 1, 0])
        check(FanMath.values(count: 4, start: 0, end: 1, shape: .toCenter), [0, 2.0 / 3, 2.0 / 3, 0])
        check(FanMath.values(count: 5, start: 0, end: 1, shape: .toCenter), [0, 0.5, 1, 0.5, 0])
        check(FanMath.values(count: 3, start: 0.2, end: 0.8, shape: .toCenter), [0.2, 0.8, 0.2])
    }

    func testEdgeCases() {
        check(FanMath.values(count: 0, start: 0, end: 1, shape: .linear), [])
        check(FanMath.values(count: -2, start: 0, end: 1, shape: .fromCenter), [])
        check(FanMath.values(count: 1, start: 0.5, end: 1, shape: .linear), [0.5])
        check(FanMath.values(count: 1, start: 1.5, end: 0, shape: .toCenter), [1])
        check(FanMath.values(count: 3, start: -0.5, end: 1.5, shape: .linear), [0, 0.5, 1])
    }
}