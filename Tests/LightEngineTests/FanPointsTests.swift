import XCTest
@testable import LightEngine

final class FanPointsTests: XCTestCase {
    private func check(_ got: [Double], _ want: [Double], file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(got.count, want.count, "count", file: file, line: line)
        for (g, w) in zip(got, want) { XCTAssertEqual(g, w, accuracy: 1e-9, file: file, line: line) }
    }

    func testInterpolate() {
        check(FanMath.interpolate(count: 5, defined: [0: 0, 4: 1]), [0, 0.25, 0.5, 0.75, 1])
        check(FanMath.interpolate(count: 5, defined: [1: 0.2, 3: 0.6]), [0.2, 0.2, 0.4, 0.6, 0.6])
        check(FanMath.interpolate(count: 6, defined: [0: 1, 2: 0, 5: 0.6]), [1, 0.5, 0, 0.2, 0.4, 0.6])
        check(FanMath.interpolate(count: 3, defined: [0: -1, 2: 2]), [0, 0.5, 1])
    }

    func testNeedsTwoPoints() {
        check(FanMath.interpolate(count: 4, defined: [0: 0.5]), [])
        check(FanMath.interpolate(count: 3, defined: [0: 0, 7: 1]), [])
        check(FanMath.interpolate(count: 0, defined: [0: 0, 1: 1]), [])
    }
}