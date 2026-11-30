import XCTest
@testable import LightEngine

final class EncoderAccelTests: XCTestCase {
    func testMultiplier() {
        XCTAssertEqual(EncoderAccel.multiplier(ticksPerSecond: 0), 1)
        XCTAssertEqual(EncoderAccel.multiplier(ticksPerSecond: 4.9), 1)
        XCTAssertEqual(EncoderAccel.multiplier(ticksPerSecond: 5), 2)
        XCTAssertEqual(EncoderAccel.multiplier(ticksPerSecond: 15), 4)
        XCTAssertEqual(EncoderAccel.multiplier(ticksPerSecond: 30), 8)
    }

    func testSpeed() {
        var s = EncoderSpeed()
        XCTAssertEqual(s.tick(at: 0), 1)
        XCTAssertEqual(s.tick(at: 0.1), 1)
        XCTAssertEqual(s.tick(at: 0.2), 2)
        var fast = EncoderSpeed()
        var last = 0
        for i in 0..<10 { last = fast.tick(at: Double(i) * 0.04) }
        XCTAssertEqual(last, 4)
        XCTAssertEqual(fast.tick(at: 5), 1)
    }
}
