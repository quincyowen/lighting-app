import XCTest
@testable import LightEngine

final class FlickerNoiseTests: XCTestCase {
    func testHash() {
        XCTAssertEqual(FlickerNoise.hash(0, seed: 0), 0)
        let h1 = FlickerNoise.hash(1, seed: 0)
        var h: UInt32 = 2654435761
        h ^= h >> 16
        h = h &* 0x85EBCA6B
        h ^= h >> 13
        XCTAssertEqual(h1, Double(h) / 4294967296.0)
        XCTAssertNotEqual(FlickerNoise.hash(1, seed: 7), h1)
        XCTAssertEqual(FlickerNoise.hash(-3, seed: 9), FlickerNoise.hash(-3, seed: 9))
        for i in -50...50 {
            let v = FlickerNoise.hash(i, seed: 42)
            XCTAssertTrue(v >= 0 && v < 1)
        }
    }

    func testNoiseAndCandle() {
        XCTAssertEqual(FlickerNoise.noise(3, seed: 5), FlickerNoise.hash(3, seed: 5))
        let a = FlickerNoise.hash(3, seed: 5), b = FlickerNoise.hash(4, seed: 5)
        XCTAssertEqual(FlickerNoise.noise(3.5, seed: 5), (a + b) / 2, accuracy: 1e-12)
        XCTAssertEqual(FlickerNoise.noise(3.25, seed: 5), a + (b - a) * 0.15625, accuracy: 1e-12)
        XCTAssertEqual(FlickerNoise.noise(-0.5, seed: 1), (FlickerNoise.hash(-1, seed: 1) + FlickerNoise.hash(0, seed: 1)) / 2, accuracy: 1e-12)
        XCTAssertEqual(FlickerNoise.candle(time: 3, speed: 2, depth: 0, seed: 1), 1)
        XCTAssertEqual(FlickerNoise.candle(time: 1.75, speed: 2, depth: 0.5, seed: 5), 1 - 0.5 * FlickerNoise.noise(3.5, seed: 5), accuracy: 1e-12)
        XCTAssertEqual(FlickerNoise.candle(time: 9, speed: -1, depth: 3, seed: 5), 1 - FlickerNoise.hash(0, seed: 5), accuracy: 1e-12)
    }
}
