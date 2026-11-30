import XCTest
@testable import LightEngine

final class X32FaderTests: XCTestCase {
    func testDB() {
        XCTAssertEqual(X32Fader.db(fromLevel: 1), 10, accuracy: 1e-9)
        XCTAssertEqual(X32Fader.db(fromLevel: 0.75), 0, accuracy: 1e-9)
        XCTAssertEqual(X32Fader.db(fromLevel: 0.5), -10, accuracy: 1e-9)
        XCTAssertEqual(X32Fader.db(fromLevel: 0.25), -30, accuracy: 1e-9)
        XCTAssertEqual(X32Fader.db(fromLevel: 0.0625), -60, accuracy: 1e-9)
        XCTAssertEqual(X32Fader.db(fromLevel: 0), -90, accuracy: 1e-9)
        XCTAssertEqual(X32Fader.db(fromLevel: 2), 10, accuracy: 1e-9)
    }

    func testLevel() {
        XCTAssertEqual(X32Fader.level(fromDB: 0), 767.0 / 1023.0, accuracy: 1e-12)
        XCTAssertEqual(X32Fader.level(fromDB: 10), 1, accuracy: 1e-12)
        XCTAssertEqual(X32Fader.level(fromDB: 20), 1, accuracy: 1e-12)
        XCTAssertEqual(X32Fader.level(fromDB: -60), 63.0 / 1023.0, accuracy: 1e-12)
        XCTAssertEqual(X32Fader.level(fromDB: -100), 0, accuracy: 1e-12)
    }

    func testText() {
        XCTAssertEqual(X32Fader.text(level: 0), "-inf")
        XCTAssertEqual(X32Fader.text(level: 1), "+10.0 dB")
        XCTAssertEqual(X32Fader.text(level: 0.75), "0.0 dB")
        XCTAssertEqual(X32Fader.text(level: 0.5), "-10.0 dB")
    }
}
