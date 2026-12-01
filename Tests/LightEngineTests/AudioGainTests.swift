import XCTest
@testable import LightEngine

final class AudioGainTests: XCTestCase {
    func testConvert() {
        XCTAssertEqual(AudioGain.decibels(1)!, 0, accuracy: 1e-12)
        XCTAssertEqual(AudioGain.decibels(0.1)!, -20, accuracy: 1e-9)
        XCTAssertEqual(AudioGain.decibels(0.5)!, -6.0206, accuracy: 1e-4)
        XCTAssertNil(AudioGain.decibels(0))
        XCTAssertNil(AudioGain.decibels(-1))
        XCTAssertEqual(AudioGain.linear(-20), 0.1, accuracy: 1e-12)
        XCTAssertEqual(AudioGain.linear(6), 1.99526, accuracy: 1e-5)
    }

    func testText() {
        XCTAssertEqual(AudioGain.text(linear: 0.5), "-6.0 dB")
        XCTAssertEqual(AudioGain.text(linear: 2), "+6.0 dB")
        XCTAssertEqual(AudioGain.text(linear: 1), "0.0 dB")
        XCTAssertEqual(AudioGain.text(linear: 0.99999), "0.0 dB")
        XCTAssertEqual(AudioGain.text(linear: 1.5), "+3.5 dB")
        XCTAssertEqual(AudioGain.text(linear: 0.001), "-60.0 dB")
        XCTAssertEqual(AudioGain.text(linear: 0), "-inf dB")
    }
}
