import XCTest
@testable import LightEngine

final class RateMeterTests: XCTestCase {
    func testSteadyRate() {
        var m = RateMeter(window: 1)
        for i in 0..<45 { m.record(at: Double(i) / 44) }
        XCTAssertEqual(m.rate(now: 1), 44, accuracy: 1e-9)
    }

    func testWindowEdgesAndSilence() {
        var m = RateMeter(window: 2)
        m.record(at: 0)
        m.record(at: 1)
        m.record(at: 2)
        XCTAssertEqual(m.rate(now: 2), 1, accuracy: 1e-9)
        XCTAssertEqual(m.rate(now: 3.5), 0.5, accuracy: 1e-9)
        XCTAssertEqual(m.rate(now: 10), 0)
        XCTAssertEqual(m.rate(now: 0.5), 0, accuracy: 1e-9)
    }

    func testTinyWindowAndCap() {
        let empty = RateMeter(window: 0)
        XCTAssertEqual(empty.rate(now: 0), 0)
        var m = RateMeter(window: 1_000_000)
        for i in 0..<10_005 { m.record(at: Double(i)) }
        XCTAssertEqual(m.rate(now: 20_000), 10_000.0 / 1_000_000, accuracy: 1e-12)
    }
}
