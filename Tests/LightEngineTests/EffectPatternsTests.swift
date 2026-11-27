import XCTest
@testable import LightEngine

final class EffectPatternsTests: XCTestCase {
    func testFill() {
        XCTAssertEqual(EffectPatterns.fill(count: 4, t: 0.5), [1, 1, 0, 0])
        XCTAssertEqual(EffectPatterns.fill(count: 4, t: 0.625), [1, 1, 0.5, 0])
        XCTAssertEqual(EffectPatterns.fill(count: 3, t: 1.5), [1, 1, 1])
        XCTAssertEqual(EffectPatterns.fill(count: 2, t: -1), [0, 0])
    }

    func testYoyo() {
        XCTAssertEqual(EffectPatterns.yoyo(0), 0)
        XCTAssertEqual(EffectPatterns.yoyo(0.25), 0.5)
        XCTAssertEqual(EffectPatterns.yoyo(0.5), 1)
        XCTAssertEqual(EffectPatterns.yoyo(0.75), 0.5)
        XCTAssertEqual(EffectPatterns.yoyo(1.25), 0.5)
    }

    func testMeteor() {
        XCTAssertEqual(EffectPatterns.meteor(count: 4, t: 0.5, tail: 2), [0, 0.5, 1, 0])
        XCTAssertEqual(EffectPatterns.meteor(count: 4, t: 0, tail: 1), [1, 0, 0, 0])
        XCTAssertEqual(EffectPatterns.meteor(count: 2, t: 0.75, tail: 0), [0, 0.5])
    }
}
