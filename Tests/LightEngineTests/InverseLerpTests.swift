import XCTest
@testable import LightEngine

final class InverseLerpTests: XCTestCase {
    func testFraction() {
        XCTAssertEqual(InverseLerp.fraction(5, lo: 0, hi: 10), 0.5, accuracy: 1e-12)
        XCTAssertEqual(InverseLerp.fraction(15, lo: 10, hi: 30), 0.25, accuracy: 1e-12)
        XCTAssertEqual(InverseLerp.fraction(25, lo: 30, hi: 10), 0.25, accuracy: 1e-12)
    }

    func testClampAndFlat() {
        XCTAssertEqual(InverseLerp.fraction(-5, lo: 0, hi: 10), 0)
        XCTAssertEqual(InverseLerp.fraction(50, lo: 0, hi: 10), 1)
        XCTAssertEqual(InverseLerp.fraction(3, lo: 4, hi: 4), 0)
    }
}
