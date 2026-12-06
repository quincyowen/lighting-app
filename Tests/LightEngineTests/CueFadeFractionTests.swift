import XCTest
@testable import LightEngine

final class CueFadeFractionTests: XCTestCase {
    func testFraction() {
        XCTAssertEqual(CueFadeFraction.fraction(elapsed: 1, delay: 2, fade: 4), 0)
        XCTAssertEqual(CueFadeFraction.fraction(elapsed: 3, delay: 2, fade: 4), 0.25, accuracy: 1e-12)
        XCTAssertEqual(CueFadeFraction.fraction(elapsed: 10, delay: 2, fade: 4), 1)
        XCTAssertEqual(CueFadeFraction.fraction(elapsed: 2, delay: 2, fade: 0), 1)
        XCTAssertEqual(CueFadeFraction.fraction(elapsed: 1, delay: -5, fade: 2), 0.5, accuracy: 1e-12)
    }

    func testRemaining() {
        XCTAssertEqual(CueFadeFraction.remaining(elapsed: 3, delay: 2, fade: 4), 3, accuracy: 1e-12)
        XCTAssertEqual(CueFadeFraction.remaining(elapsed: 9, delay: 2, fade: 4), 0)
        XCTAssertEqual(CueFadeFraction.remaining(elapsed: 0, delay: -1, fade: 2), 2, accuracy: 1e-12)
    }
}
