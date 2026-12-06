import XCTest
@testable import LightEngine

final class ValueSweepTests: XCTestCase {
    func testLinearAndEase() {
        XCTAssertEqual(ValueSweep.values(count: 5, from: 0, to: 1, curve: .linear), [0, 0.25, 0.5, 0.75, 1])
        XCTAssertEqual(ValueSweep.values(count: 3, from: 0, to: 10, curve: .easeInOut), [0, 5, 10])
        XCTAssertEqual(ValueSweep.values(count: 5, from: 0, to: 1, curve: .easeInOut)[1], 0.15625, accuracy: 1e-12)
        XCTAssertEqual(ValueSweep.values(count: 1, from: 7, to: 9, curve: .linear), [7])
        XCTAssertEqual(ValueSweep.values(count: 0, from: 7, to: 9, curve: .log), [])
    }

    func testLog() {
        let v = ValueSweep.values(count: 3, from: 1, to: 100, curve: .log)
        XCTAssertEqual(v[0], 1); XCTAssertEqual(v[1], 10, accuracy: 1e-9); XCTAssertEqual(v[2], 100)
        XCTAssertEqual(ValueSweep.values(count: 3, from: 0, to: 100, curve: .log), [0, 50, 100])
        XCTAssertEqual(SweepCurve(rawValue: "easeInOut"), .easeInOut)
    }
}
