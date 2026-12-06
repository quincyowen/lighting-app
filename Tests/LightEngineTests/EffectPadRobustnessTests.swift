import XCTest
@testable import LightEngine

/// Regression tests for the 21a42b3 beta crash: EffectPad.stamp trapped on an empty
/// `top...bottom` / `left...right` range when a burst or swipe particle drifted past the pad
/// edge (particles live until 1.25, the grid ends at 1.0), and on Int(Double) of NaN/huge values.
final class EffectPadRobustnessTests: XCTestCase {
    private let edges: [(Double, Double)] = [
        (0, 0), (1, 0), (0, 1), (1, 1), (0.5, 0), (0.5, 1), (0, 0.5), (1, 0.5),
    ]

    private func assertSane(_ pad: EffectPad, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(pad.pixels.count, pad.width * pad.height, file: file, line: line)
        for p in pad.pixels {
            XCTAssertTrue(p.level.isFinite && p.level >= 0 && p.level <= 1, "level \(p.level)", file: file, line: line)
        }
        for particle in pad.particles {
            XCTAssertTrue(particle.x.isFinite && particle.y.isFinite, file: file, line: line)
        }
    }

    func testBurstAndSwipeParticlesLeavingEveryEdgeAndCorner() {
        for brush in EffectPad.Brush.allCases {
            for (x, y) in edges {
                var pad = EffectPad(brush: brush, seed: 7)
                pad.beginStroke(x: x, y: y)
                pad.continueStroke(x: x, y: y)
                pad.continueStroke(x: 1 - x, y: 1 - y)
                pad.continueStroke(x: x, y: y)
                pad.endStroke()
                for _ in 0..<120 { pad.tick(dt: 1.0 / 60) }
                assertSane(pad)
            }
        }
    }

    func testParticleJustPastBottomEdgeDoesNotTrap() {
        // Small particle radius and fast particles so they reach y in (1, 1.25) while alive.
        var pad = EffectPad(width: 32, height: 18, brush: .burst, radius: 0.08, seed: 3)
        pad.particleSpeed = 2
        pad.particleLife = 2
        pad.burstCount = 16
        pad.beginStroke(x: 0.5, y: 0.99)
        for _ in 0..<30 {
            pad.tick(dt: 1.0 / 120)
            assertSane(pad)
        }
        XCTAssertGreaterThan(pad.pixels.map(\.level).max() ?? 0, 0)
    }

    func testHugeAndInfiniteRadius() {
        for r in [10.0, 1e12, 1e300, Double.greatestFiniteMagnitude, .infinity] {
            for brush in EffectPad.Brush.allCases {
                var pad = EffectPad(brush: brush, radius: 0.1, seed: 5)
                pad.radius = r
                pad.beginStroke(x: 0.5, y: 0.5)
                pad.continueStroke(x: 0.9, y: 0.1)
                pad.endStroke()
                for _ in 0..<10 { pad.tick(dt: 0.05) }
                assertSane(pad)
            }
        }
    }

    func testNonFiniteInputs() {
        for brush in EffectPad.Brush.allCases {
            var pad = EffectPad(brush: brush, seed: 9)
            pad.particleSpeed = .nan
            pad.beginStroke(x: .nan, y: .infinity)
            pad.continueStroke(x: -.infinity, y: .nan)
            pad.continueStroke(x: 0.2, y: 0.8)
            pad.endStroke()
            pad.tick(dt: .nan)
            pad.tick(dt: .infinity)
            pad.tick(dt: -1)
            pad.radius = .nan
            pad.particleSpeed = .infinity
            pad.waveSpeed = .nan
            pad.beginStroke(x: 0.1, y: 0.1)
            pad.continueStroke(x: 0.9, y: 0.9)
            pad.endStroke()
            for _ in 0..<20 { pad.tick(dt: 1.0 / 60) }
            assertSane(pad)
        }
    }

    func testResizedGridDoesNotIndexOutOfRange() {
        var pad = EffectPad(width: 8, height: 4, brush: .swipe, seed: 2)
        pad.width = 64
        pad.height = 64
        pad.beginStroke(x: 0.1, y: 0.1)
        pad.continueStroke(x: 0.95, y: 0.95)
        pad.endStroke()
        for _ in 0..<30 { pad.tick(dt: 1.0 / 60) }
        XCTAssertEqual(pad.pixels.count, 64 * 64)
        assertSane(pad)
    }

    func testLongSoakEveryBrush() {
        for brush in EffectPad.Brush.allCases {
            var pad = EffectPad(brush: brush, seed: 11)
            var state: UInt64 = 0x1234_5678
            func next() -> Double {
                state = state &* 6364136223846793005 &+ 1442695040888963407
                return Double(state >> 11) / 9007199254740992.0 * 1.6 - 0.3   // -0.3 ... 1.3
            }
            for frame in 0..<6_000 {   // 100 s at 60 fps; the app soak covers longer runs
                switch frame % 90 {
                case 0: pad.beginStroke(x: next(), y: next())
                case 1..<20: pad.continueStroke(x: next(), y: next())
                case 20: pad.endStroke()
                default: break
                }
                if frame % 900 == 0 { pad.radius = [0.0, 0.02, 0.12, 0.5, 2][frame / 900 % 5] }
                pad.tick(dt: 1.0 / 60)
            }
            assertSane(pad)
            XCTAssertLessThanOrEqual(pad.particles.count, 64)
            XCTAssertLessThanOrEqual(pad.waves.count, 4)
        }
    }

    /// Judson's repro: choose Burst, single tap (no drag) on the pad -> crash on the next frames.
    /// A tap is beginStroke + endStroke with no continueStroke (zero-length stroke).
    func testSingleTapNoDragEveryBrushCenterEdgesAndCorners() {
        let spots = edges + [(0.5, 0.5), (0.25, 0.75), (0.001, 0.999)]
        for brush in EffectPad.Brush.allCases {
            for (x, y) in spots {
                var pad = EffectPad(brush: brush, seed: 13)
                pad.beginStroke(x: x, y: y)
                pad.endStroke()
                for _ in 0..<90 { pad.tick(dt: 1.0 / 60) }
                assertSane(pad)
                // Same spot tapped twice (continueStroke with a zero-length segment).
                pad.beginStroke(x: x, y: y)
                pad.continueStroke(x: x, y: y)
                pad.endStroke()
                for _ in 0..<90 { pad.tick(dt: 1.0 / 60) }
                assertSane(pad)
            }
        }
    }

    func testSoakTapsAndDragsEveryBrushWithUITiming() {
        // Mirrors EffectPadPanel: dt is wall-clock clamped to 0...0.1, coordinates clamped to 0...1.
        for brush in EffectPad.Brush.allCases {
            var pad = EffectPad(brush: brush, seed: 21)
            var state: UInt64 = 0xC0FFEE
            func rnd() -> Double {
                state = state &* 6364136223846793005 &+ 1442695040888963407
                return Double(state >> 11) / 9007199254740992.0
            }
            for frame in 0..<4_000 {
                let phase = frame % 40
                if phase == 0 {
                    let x = rnd() < 0.3 ? Double(Int(rnd() * 2)) : rnd()   // often exactly on an edge
                    let y = rnd() < 0.3 ? Double(Int(rnd() * 2)) : rnd()
                    pad.beginStroke(x: x, y: y)
                    if frame % 80 == 0 { pad.endStroke() }                  // tap
                } else if phase < 12 && frame % 80 != 0 {
                    pad.continueStroke(x: min(1, max(0, rnd() * 1.4 - 0.2)), y: min(1, max(0, rnd() * 1.4 - 0.2)))
                } else if phase == 12 {
                    pad.endStroke()
                }
                pad.tick(dt: min(0.1, rnd() < 0.02 ? 0.1 : 1.0 / 60))
            }
            assertSane(pad)
        }
    }
}
