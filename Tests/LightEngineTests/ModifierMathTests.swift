import XCTest
@testable import LightEngine

final class ModifierMathTests: XCTestCase {
    func testMultiplicative() {
        XCTAssertEqual(ModifierMath.dimmer(0.5, scale: 1.5), 0.75, accuracy: 1e-9)
        XCTAssertEqual(ModifierMath.dimmer(0.8, scale: 1.5), 1, accuracy: 1e-9)
        XCTAssertEqual(ModifierMath.dimmer(0.5, scale: 0), 0, accuracy: 1e-9)
        XCTAssertEqual(ModifierMath.dimmer(0.5, scale: -2), 0, accuracy: 1e-9)
        XCTAssertEqual(ModifierMath.fadeTime(2, scale: 2), 4, accuracy: 1e-9)
        XCTAssertEqual(ModifierMath.fadeTime(2, scale: 0), 0, accuracy: 1e-9)
    }

    func testAdditive() {
        XCTAssertEqual(ModifierMath.hue(350, shift: 20), 10, accuracy: 1e-9)
        XCTAssertEqual(ModifierMath.hue(10, shift: -20), 350, accuracy: 1e-9)
        XCTAssertEqual(ModifierMath.hue(0, shift: 360), 0, accuracy: 1e-9)
        XCTAssertEqual(ModifierMath.hue(100, shift: -460), 0, accuracy: 1e-9)
        XCTAssertEqual(ModifierMath.angle(100, offset: 100, range: -270...270), 200, accuracy: 1e-9)
        XCTAssertEqual(ModifierMath.angle(200, offset: 100, range: -270...270), 270, accuracy: 1e-9)
        XCTAssertEqual(ModifierMath.angle(0, offset: 250, range: -270...270), 180, accuracy: 1e-9)
        XCTAssertEqual(ModifierMath.angle(-100, offset: -250, range: -270...270), -270, accuracy: 1e-9)
        XCTAssertEqual(ModifierMath.colorTemperature(3200, shift: 6000), 8200, accuracy: 1e-9)
        XCTAssertEqual(ModifierMath.colorTemperature(3200, shift: -9000), 0, accuracy: 1e-9)
    }

    func testBeatAndSpeed() {
        XCTAssertEqual(ModifierMath.beatMultiplier(4, 4), 12, accuracy: 1e-9)
        XCTAssertEqual(ModifierMath.beatMultiplier(0.5, 0.5), 0.25, accuracy: 1e-9)
        XCTAssertEqual(ModifierMath.beatMultiplier(1.0 / 6, 1.0 / 6), 1.0 / 12, accuracy: 1e-9)
        XCTAssertEqual(ModifierMath.speed(delta: 0.5, speed: 2), 1, accuracy: 1e-9)
        XCTAssertEqual(ModifierMath.speed(delta: 0.5, speed: 0), 0, accuracy: 1e-9)
    }
}