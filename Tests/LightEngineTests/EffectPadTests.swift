import XCTest
@testable import LightEngine

final class EffectPadTests: XCTestCase {
    func canvas() -> EffectPad {
        var pad = EffectPad(width: 21, height: 11, trailSeconds: 0.5, seed: 7)
        pad.palette = [PadRGB(0, 0.2, 1)]
        return pad
    }

    func testDotStampsTheCenterAndMissesTheCorner() {
        var pad = canvas()
        pad.brush = .dot
        pad.beginStroke(x: 0.5, y: 0.5)
        let hit = pad.sample(x: 0.5, y: 0.5)
        XCTAssertEqual(hit.level, 1, accuracy: 0.001)
        XCTAssertEqual(hit.color, PadRGB(0, 0.2, 1))
        XCTAssertEqual(pad.sample(x: 0.02, y: 0.02).level, 0, accuracy: 0.001)
        XCTAssertTrue(pad.particles.isEmpty)
        XCTAssertTrue(pad.waves.isEmpty)
    }

    func testStrokeFillsTheGapBetweenPoints() {
        var pad = canvas()
        pad.beginStroke(x: 0.1, y: 0.5)
        pad.continueStroke(x: 0.9, y: 0.5)
        XCTAssertEqual(pad.sample(x: 0.5, y: 0.5).level, 1, accuracy: 0.001)
    }

    func testTrailHalfLife() {
        var pad = canvas()
        pad.trailSeconds = 0.5
        pad.beginStroke(x: 0.5, y: 0.5)
        pad.tick(dt: 0.5)
        XCTAssertEqual(pad.sample(x: 0.5, y: 0.5).level, 0.5, accuracy: 0.02)
        pad.tick(dt: 0.5)
        XCTAssertEqual(pad.sample(x: 0.5, y: 0.5).level, 0.25, accuracy: 0.02)
    }

    func testClearDropsPaintParticlesAndWaves() {
        var pad = canvas()
        pad.brush = .burst
        pad.beginStroke(x: 0.5, y: 0.5)
        XCTAssertFalse(pad.particles.isEmpty)
        pad.clear()
        XCTAssertEqual(pad.sample(x: 0.5, y: 0.5).level, 0, accuracy: 0.001)
        XCTAssertTrue(pad.particles.isEmpty)
        XCTAssertTrue(pad.waves.isEmpty)
    }

    func testBurstThrowsParticlesOutward() {
        var pad = canvas()
        pad.brush = .burst
        pad.burstCount = 8
        pad.particleSpeed = 0.85
        pad.beginStroke(x: 0.5, y: 0.5)
        XCTAssertEqual(pad.particles.count, 8)
        for particle in pad.particles {
            let speed = sqrt(particle.vx * particle.vx + particle.vy * particle.vy)
            XCTAssertEqual(speed, 0.85, accuracy: 0.001)
        }
        pad.tick(dt: 0.4)
        let traveled = pad.particles.contains { particle in
            let dx = particle.x - 0.5
            let dy = particle.y - 0.5
            return sqrt(dx * dx + dy * dy) > 0.25
        }
        XCTAssertTrue(traveled)
        XCTAssertGreaterThan(pad.sample(x: 0.5, y: 0.5).level, 0.2)
    }

    func testSwipeSendsAWaveAheadOfTheStroke() {
        var pad = canvas()
        pad.brush = .swipe
        pad.waveSpeed = 1.1
        pad.beginStroke(x: 0.15, y: 0.5)
        pad.continueStroke(x: 0.28, y: 0.5)
        pad.continueStroke(x: 0.36, y: 0.5)
        XCTAssertEqual(pad.waves.count, 1)
        XCTAssertGreaterThan(pad.waves[0].dirX, 0.9)
        pad.tick(dt: 0.45)
        XCTAssertGreaterThan(pad.sample(x: 0.85, y: 0.5).level, 0.5)
        XCTAssertLessThan(pad.sample(x: 0.85, y: 0.05).level, 0.05)
        pad.tick(dt: 1.2)
        XCTAssertTrue(pad.waves.isEmpty)
    }

    func testBilinearSampleBlendsALitPixelWithADarkOne() {
        var pad = EffectPad(width: 5, height: 1, palette: [PadRGB(1, 0, 0)])
        var rgba = [UInt8](repeating: 0, count: 5 * 4)
        rgba[0] = 255
        rgba[3] = 255
        pad.ingest(PixelFrame(width: 5, height: 1, rgba: rgba))
        let center = pad.sample(x: 0.1, y: 0.5)
        XCTAssertEqual(center.level, 1, accuracy: 0.001)
        XCTAssertEqual(center.color.r, 1, accuracy: 0.001)
        let edge = pad.sample(x: 0.2, y: 0.5)
        XCTAssertEqual(edge.level, 0.5, accuracy: 0.02)
        XCTAssertEqual(edge.color.r, 1, accuracy: 0.001)
    }
}
