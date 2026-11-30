import XCTest
@testable import LightEngine

final class RateMasterTests: XCTestCase {
    func testMultiplier() {
        XCTAssertEqual(RateMaster.multiplier(fader: 0), 4, accuracy: 1e-9)
        XCTAssertEqual(RateMaster.multiplier(fader: 0.5), 1, accuracy: 1e-9)
        XCTAssertEqual(RateMaster.multiplier(fader: 1), 0.25, accuracy: 1e-9)
        XCTAssertEqual(RateMaster.multiplier(fader: 0.25), 2, accuracy: 1e-9)
        XCTAssertEqual(RateMaster.multiplier(fader: 9), 0.25, accuracy: 1e-9)
    }

    func testScaledAndInverse() {
        XCTAssertEqual(RateMaster.scaled(seconds: 3, fader: 0.25), 6, accuracy: 1e-9)
        XCTAssertEqual(RateMaster.scaled(seconds: -2, fader: 0), 0, accuracy: 1e-9)
        XCTAssertEqual(RateMaster.fader(forMultiplier: 2), 0.25, accuracy: 1e-9)
        XCTAssertEqual(RateMaster.fader(forMultiplier: 0.5), 0.75, accuracy: 1e-9)
        XCTAssertEqual(RateMaster.fader(forMultiplier: 100), 0, accuracy: 1e-9)
        XCTAssertEqual(RateMaster.fader(forMultiplier: 0), 1, accuracy: 1e-9)
    }
}
