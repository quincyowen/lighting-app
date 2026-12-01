import XCTest
@testable import LightEngine

final class ClockOffsetTests: XCTestCase {
    func testOffsetAndDelay() {
        XCTAssertEqual(ClockOffset.offset(t1: 100, t2: 150.5, t3: 150.6, t4: 101.1), 50, accuracy: 1e-9)
        XCTAssertEqual(ClockOffset.delay(t1: 100, t2: 150.5, t3: 150.6, t4: 101.1), 1.0, accuracy: 1e-9)
        XCTAssertEqual(ClockOffset.offset(t1: 10, t2: 8, t3: 8, t4: 10), -2, accuracy: 1e-9)
    }

    func testBest() {
        let samples: [[Double]] = [[0, 5.2, 5.2, 0.4], [1, 6.05, 6.05, 1.1], [2, 7], [3, 9, 9, 2]]
        XCTAssertEqual(ClockOffset.best(samples) ?? 0, 5.0, accuracy: 1e-9)
        XCTAssertEqual(ClockOffset.best([[0, 1, 1, 0.2], [5, 6, 6, 5.2]]) ?? 0, 0.9, accuracy: 1e-9)
        XCTAssertNil(ClockOffset.best([[3, 9, 9, 2]]))
        XCTAssertNil(ClockOffset.best([]))
    }
}
