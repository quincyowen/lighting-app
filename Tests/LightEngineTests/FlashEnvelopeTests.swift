import XCTest
@testable import LightEngine

final class FlashEnvelopeTests: XCTestCase {
    func testHeld() {
        let e = FlashEnvelope(attack: 0.5, decay: 0.5, sustain: 0.6, release: 1)
        XCTAssertEqual(e.level(at: 0.25, releasedAt: nil), 0.5, accuracy: 1e-12)
        XCTAssertEqual(e.level(at: 0.5, releasedAt: nil), 1, accuracy: 1e-12)
        XCTAssertEqual(e.level(at: 0.75, releasedAt: nil), 0.8, accuracy: 1e-12)
        XCTAssertEqual(e.level(at: 2, releasedAt: nil), 0.6, accuracy: 1e-12)
        XCTAssertEqual(e.level(at: -1, releasedAt: nil), 0)
        XCTAssertEqual(e.level(at: 0.2, releasedAt: 0.25), 0.4, accuracy: 1e-12)
    }

    func testRelease() {
        let e = FlashEnvelope(attack: 0.5, decay: 0.5, sustain: 0.6, release: 1)
        XCTAssertEqual(e.level(at: 0.75, releasedAt: 0.25), 0.25, accuracy: 1e-12)
        XCTAssertEqual(e.level(at: 1.5, releasedAt: 0.25), 0)
        XCTAssertEqual(e.level(at: 2.5, releasedAt: 2), 0.3, accuracy: 1e-12)
        let snap = FlashEnvelope(attack: 0, decay: 0, sustain: 1.5, release: 0)
        XCTAssertEqual(snap.level(at: 0, releasedAt: nil), 1)
        XCTAssertEqual(snap.level(at: 0.9, releasedAt: 1), 1)
        XCTAssertEqual(snap.level(at: 1, releasedAt: 1), 0)
        let neg = FlashEnvelope(attack: -1, decay: 1, sustain: 0.5, release: 2)
        XCTAssertEqual(neg.level(at: 0.5, releasedAt: nil), 0.75, accuracy: 1e-12)
    }
}
