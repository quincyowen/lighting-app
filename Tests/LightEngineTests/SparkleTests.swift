import XCTest
@testable import LightEngine

final class SparkleTests: XCTestCase {
    func testHashRangeAndDeterminism() {
        for i in 0..<50 {
            let v = Sparkle.hash(seed: 7, index: i, step: 3)
            XCTAssertGreaterThanOrEqual(v, 0)
            XCTAssertLessThan(v, 1)
            XCTAssertEqual(v, Sparkle.hash(seed: 7, index: i, step: 3))
        }
    }

    func testLevels() {
        XCTAssertEqual(Sparkle.levels(count: 5, step: 1, density: 0, seed: 1), [0, 0, 0, 0, 0])
        XCTAssertEqual(Sparkle.levels(count: 5, step: 1, density: 1, seed: 1), [1, 1, 1, 1, 1])
        XCTAssertEqual(Sparkle.levels(count: 0, step: 1, density: 0.5, seed: 1), [])
        let on = Sparkle.levels(count: 200, step: 4, density: 0.5, seed: 99).filter { $0 == 1 }.count
        XCTAssertGreaterThan(on, 60)
        XCTAssertLessThan(on, 140)
        XCTAssertNotEqual(Sparkle.levels(count: 32, step: 1, density: 0.5, seed: 5), Sparkle.levels(count: 32, step: 2, density: 0.5, seed: 5))
        XCTAssertEqual(Sparkle.levels(count: 8, step: 3, density: 0.5, seed: 42), [0, 1, 0, 1, 0, 0, 1, 0])
    }
}
