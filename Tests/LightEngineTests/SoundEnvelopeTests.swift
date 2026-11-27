import XCTest
@testable import LightEngine

final class SoundEnvelopeTests: XCTestCase {
    func testStep() {
        XCTAssertEqual(SoundEnvelope.step(level: 0, input: 1, attack: 0.1, release: 0.5, dt: 0.05), 0.5)
        XCTAssertEqual(SoundEnvelope.step(level: 1, input: 0, attack: 0.1, release: 0.5, dt: 0.25), 0.5)
        XCTAssertEqual(SoundEnvelope.step(level: 0.2, input: 1, attack: 0, release: 1, dt: 0.01), 1)
        XCTAssertEqual(SoundEnvelope.step(level: 0, input: 1, attack: 0.1, release: 1, dt: 1), 1)
    }

    func testGate() {
        XCTAssertEqual(SoundEnvelope.gate(0.1, threshold: 0.2), 0)
        XCTAssertEqual(SoundEnvelope.gate(0.75, threshold: 0.5), 0.5)
        XCTAssertEqual(SoundEnvelope.gate(1, threshold: 1), 1)
        XCTAssertEqual(SoundEnvelope.gate(0.5, threshold: 1), 0)
    }
}
