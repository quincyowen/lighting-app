import XCTest
@testable import LightEngine

final class ParticleFieldTests: XCTestCase {
    func testStepAndFade() {
        var f = ParticleField(drag: 0.5, lifetime: 2)
        f.emit(x: 0.5, y: 0.5, vx: 0.2, vy: 0)
        f.step(dt: 0.5)
        XCTAssertEqual(f.particles.count, 1)
        XCTAssertEqual(f.particles[0].x, 0.6, accuracy: 1e-12)
        XCTAssertEqual(f.particles[0].vx, 0.15, accuracy: 1e-12)
        XCTAssertEqual(f.particles[0].life, 0.75, accuracy: 1e-12)
        f.step(dt: 0)
        XCTAssertEqual(f.particles[0].life, 0.75, accuracy: 1e-12)
        f.step(dt: 1.5)
        XCTAssertEqual(f.particles.count, 0)
    }

    func testBoundsCapAndRender() {
        var f = ParticleField(maxParticles: 2, drag: 0, lifetime: 1)
        f.emit(x: 0.95, y: 0.1, vx: 1, vy: 0)
        f.emit(x: 0.1, y: 0.1, vx: 0, vy: 0)
        f.emit(x: 1.0, y: 1.0, vx: 0, vy: 0)
        XCTAssertEqual(f.particles.map(\.x), [0.1, 1.0])
        f.emit(x: 0.9, y: 0.9, vx: 0.5, vy: 0)
        f.step(dt: 0.25)
        XCTAssertEqual(f.particles.count, 1)
        XCTAssertEqual(f.render(cols: 2, rows: 2), [0, 0, 0, 0.75])
        XCTAssertEqual(f.render(cols: 0, rows: 2), [])
    }
}
