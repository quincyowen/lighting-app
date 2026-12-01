import XCTest
@testable import LightEngine

final class TempoMapTests: XCTestCase {
    func testDefaultTempo() {
        let m = TempoMap(ppq: 480, tempos: [])
        XCTAssertEqual(m.seconds(atTick: 960), 1, accuracy: 1e-12)
        XCTAssertEqual(m.tick(atSeconds: 1.5), 1440)
        XCTAssertEqual(m.bpm(atTick: 100), 120, accuracy: 1e-12)
        XCTAssertEqual(TempoMap(ppq: 0, tempos: []).seconds(atTick: 480), 0.5, accuracy: 1e-12)
    }

    func testChanges() {
        let m = TempoMap(ppq: 96, tempos: [[192, 1_000_000], [0, 600_000], [192, 250_000], [-5, 1], [50], [300, 0]])
        XCTAssertEqual(m.seconds(atTick: 96), 0.6, accuracy: 1e-12)
        XCTAssertEqual(m.seconds(atTick: 192), 1.2, accuracy: 1e-12)
        XCTAssertEqual(m.seconds(atTick: 384), 1.7, accuracy: 1e-12)
        XCTAssertEqual(m.seconds(atTick: -10), 0)
        XCTAssertEqual(m.tick(atSeconds: 1.2), 192)
        XCTAssertEqual(m.tick(atSeconds: 1.45), 288)
        XCTAssertEqual(m.tick(atSeconds: 0.3), 48)
        XCTAssertEqual(m.tick(atSeconds: -1), 0)
        XCTAssertEqual(m.bpm(atTick: 191), 100, accuracy: 1e-9)
        XCTAssertEqual(m.bpm(atTick: 192), 240, accuracy: 1e-9)
        XCTAssertEqual(m.bpm(atTick: -4), 100, accuracy: 1e-9)
    }
}
