import XCTest
@testable import LightEngine

final class SoloMathTests: XCTestCase {
    func testKill() {
        XCTAssertEqual(SoloMath.kill(active: ["a", "b", "x"], pressed: "c", scope: ["a", "b", "c"]), ["c", "x"])
        XCTAssertEqual(SoloMath.kill(active: [], pressed: "a", scope: ["a"]), ["a"])
        XCTAssertEqual(SoloMath.kill(active: ["a"], pressed: "a", scope: ["a", "b"]), ["a"])
    }

    func testSwap() {
        XCTAssertEqual(SoloMath.swapMultipliers(active: ["a", "b", "house"], held: "c", exempt: ["house"]),
                       ["a": 0, "b": 0, "house": 1, "c": 1])
        XCTAssertEqual(SoloMath.swapMultipliers(active: [], held: "c", exempt: []), ["c": 1])
    }

    func testTemp() {
        XCTAssertEqual(SoloMath.tempLevel(pressedAt: 0, releasedAt: nil, now: 1, fadeIn: 2, fadeOut: 2), 0.5)
        XCTAssertEqual(SoloMath.tempLevel(pressedAt: 0, releasedAt: nil, now: 3, fadeIn: 2, fadeOut: 2), 1)
        XCTAssertEqual(SoloMath.tempLevel(pressedAt: 0, releasedAt: 4, now: 5, fadeIn: 2, fadeOut: 2), 0.5)
        XCTAssertEqual(SoloMath.tempLevel(pressedAt: 0, releasedAt: 1, now: 2, fadeIn: 2, fadeOut: 2), 0.25)
        XCTAssertEqual(SoloMath.tempLevel(pressedAt: 0, releasedAt: 4, now: 5, fadeIn: 2, fadeOut: 0), 0)
        XCTAssertEqual(SoloMath.tempLevel(pressedAt: 0, releasedAt: 4, now: 9, fadeIn: 2, fadeOut: 2), 0)
        XCTAssertEqual(SoloMath.tempLevel(pressedAt: 0, releasedAt: nil, now: -1, fadeIn: 2, fadeOut: 2), 0)
        XCTAssertEqual(SoloMath.tempLevel(pressedAt: 0, releasedAt: nil, now: 0, fadeIn: 0, fadeOut: 2), 1)
    }
}